import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/shipping/domain/entities/admin_shipping_rate.dart';
import 'package:matjary_admin/features/shipping/domain/repositories/shipping_repository.dart';
import 'package:matjary_admin/features/shipping/domain/usecases/get_shipping_rates.dart';
import 'package:matjary_admin/features/shipping/presentation/cubit/shipping_state.dart';

/// Shipping rates list with client-side search over the fixed 27
/// governorates. Edits update the loaded list in place from the
/// server's returned row and re-sort cheapest-first, matching the
/// fetch order.
class ShippingCubit extends Cubit<ShippingState> {
  ShippingCubit({required this._getShippingRates, required this._repository})
    : super(const ShippingState());

  final GetShippingRates _getShippingRates;
  final ShippingRepository _repository;

  Future<void> load() async {
    if (state.status != ShippingStatus.loaded) {
      emit(state.copyWith(status: ShippingStatus.loading, clearFailure: true));
    } else {
      emit(state.copyWith(isRefreshing: true, clearFailure: true));
    }
    final result = await _getShippingRates();
    if (isClosed) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          // Keep showing the last good list if a refresh fails.
          status: state.status == ShippingStatus.loaded
              ? ShippingStatus.loaded
              : ShippingStatus.failure,
          failure: failure,
          isRefreshing: false,
        ),
      ),
      (rates) => emit(
        state.copyWith(
          status: ShippingStatus.loaded,
          rates: rates,
          clearFailure: true,
          isRefreshing: false,
        ),
      ),
    );
  }

  void setQuery(String query) => emit(state.copyWith(query: query));

  /// Returns the failure for the editor dialog to show inline, or
  /// null on success (announced by snackbar).
  Future<Failure?> saveShippingRate(
    AdminShippingRate rate,
    ShippingRateDraft draft,
  ) async {
    if (state.busyGovernorateCode != null) {
      return const UnexpectedFailure('busy');
    }
    emit(state.copyWith(busyGovernorateCode: rate.governorateCode));
    final result = await _repository.updateShippingRate(
      rate.governorateCode,
      draft,
    );
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(state.copyWith(clearBusyGovernorateCode: true));
        return failure;
      },
      (saved) {
        final rates =
            [
              for (final item in state.rates)
                if (item.governorateCode == saved.governorateCode)
                  saved
                else
                  item,
            ]..sort((a, b) {
              final byFee = a.fee.compareTo(b.fee);
              return byFee != 0 ? byFee : a.nameEn.compareTo(b.nameEn);
            });
        emit(
          state.copyWith(
            rates: rates,
            lastSavedGovernorate: saved.governorateCode,
            actionCounter: state.actionCounter + 1,
            clearBusyGovernorateCode: true,
          ),
        );
        return null;
      },
    );
  }
}
