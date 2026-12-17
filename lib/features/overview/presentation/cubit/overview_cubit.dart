import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matjary_admin/features/overview/domain/usecases/get_overview.dart';
import 'package:matjary_admin/features/overview/presentation/cubit/overview_state.dart';

class OverviewCubit extends Cubit<OverviewState> {
  OverviewCubit({required this._getOverview}) : super(const OverviewState());

  final GetOverview _getOverview;

  Future<void> load() async {
    if (state.stats == null) {
      emit(const OverviewState(status: OverviewStatus.loading));
    } else {
      emit(state.copyWith(isRefreshing: true, clearFailure: true));
    }
    final result = await _getOverview();
    result.fold(
      (failure) => emit(
        state.copyWith(
          // Keep showing the last good numbers if a refresh fails.
          status: state.stats == null
              ? OverviewStatus.failure
              : OverviewStatus.loaded,
          failure: failure,
          isRefreshing: false,
        ),
      ),
      (stats) =>
          emit(OverviewState(status: OverviewStatus.loaded, stats: stats)),
    );
  }
}
