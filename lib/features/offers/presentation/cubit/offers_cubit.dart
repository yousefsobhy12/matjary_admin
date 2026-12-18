import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/offers/domain/entities/admin_promo_code.dart';
import 'package:matjary_admin/features/offers/domain/repositories/offers_repository.dart';
import 'package:matjary_admin/features/offers/domain/usecases/get_promo_codes.dart';
import 'package:matjary_admin/features/offers/presentation/cubit/offers_state.dart';

/// Promo codes list with client-side search/filter (the table is
/// small by nature) and row actions. Mutations update the loaded
/// list in place from the server's returned row, so the page
/// never refetches just to show its own change.
class OffersCubit extends Cubit<OffersState> {
  OffersCubit({required this._getPromoCodes, required this._repository})
    : super(const OffersState());

  final GetPromoCodes _getPromoCodes;
  final OffersRepository _repository;

  Future<void> load() async {
    if (state.status != OffersStatus.loaded) {
      emit(state.copyWith(status: OffersStatus.loading, clearFailure: true));
    } else {
      emit(state.copyWith(isRefreshing: true, clearFailure: true));
    }
    final result = await _getPromoCodes();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          // Keep showing the last good list if a refresh fails.
          status: state.status == OffersStatus.loaded
              ? OffersStatus.loaded
              : OffersStatus.failure,
          failure: failure,
          isRefreshing: false,
        ),
      ),
      (codes) => emit(
        state.copyWith(
          status: OffersStatus.loaded,
          codes: codes,
          clearFailure: true,
          isRefreshing: false,
        ),
      ),
    );
  }

  void setQuery(String query) => emit(state.copyWith(query: query));

  void setStatusFilter(PromoStatusFilter filter) =>
      emit(state.copyWith(statusFilter: filter));

  /// Creates ([promoCodeId] null) or updates a code. Returns the
  /// failure for the editor dialog to show inline, or null on
  /// success (announced by snackbar like the other actions).
  Future<Failure?> savePromoCode(
    String? promoCodeId,
    PromoCodeDraft draft,
  ) async {
    if (state.busyCodeId != null) return const UnexpectedFailure('busy');
    emit(state.copyWith(busyCodeId: promoCodeId ?? ''));
    final result = promoCodeId == null
        ? await _repository.createPromoCode(draft)
        : await _repository.updatePromoCode(promoCodeId, draft);
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(state.copyWith(clearBusyCodeId: true));
        return failure;
      },
      (saved) {
        emit(
          state.copyWith(
            codes: promoCodeId == null
                ? [saved, ...state.codes]
                : [
                    for (final code in state.codes)
                      if (code.id == saved.id) saved else code,
                  ],
            lastAction: promoCodeId == null
                ? OffersAction.created
                : OffersAction.updated,
            clearActionFailure: true,
            actionCounter: state.actionCounter + 1,
            clearBusyCodeId: true,
          ),
        );
        return null;
      },
    );
  }

  Future<void> toggleActive(AdminPromoCode code) async {
    if (state.busyCodeId != null) return;
    emit(state.copyWith(busyCodeId: code.id));
    final result = await _repository.setPromoCodeActive(
      code.id,
      !code.isActive,
    );
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          actionFailure: failure,
          clearLastAction: true,
          actionCounter: state.actionCounter + 1,
          clearBusyCodeId: true,
        ),
      ),
      (_) => emit(
        state.copyWith(
          codes: [
            for (final item in state.codes)
              if (item.id == code.id)
                item.copyWith(isActive: !code.isActive)
              else
                item,
          ],
          lastAction: code.isActive
              ? OffersAction.deactivated
              : OffersAction.activated,
          clearActionFailure: true,
          actionCounter: state.actionCounter + 1,
          clearBusyCodeId: true,
        ),
      ),
    );
  }

  Future<void> deletePromoCode(AdminPromoCode code) async {
    if (state.busyCodeId != null) return;
    emit(state.copyWith(busyCodeId: code.id));
    final result = await _repository.deletePromoCode(code.id);
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          actionFailure: failure,
          clearLastAction: true,
          actionCounter: state.actionCounter + 1,
          clearBusyCodeId: true,
        ),
      ),
      (_) => emit(
        state.copyWith(
          codes: [
            for (final item in state.codes)
              if (item.id != code.id) item,
          ],
          lastAction: OffersAction.deleted,
          clearActionFailure: true,
          actionCounter: state.actionCounter + 1,
          clearBusyCodeId: true,
        ),
      ),
    );
  }
}
