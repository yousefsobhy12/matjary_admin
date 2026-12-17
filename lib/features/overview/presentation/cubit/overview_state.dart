import 'package:equatable/equatable.dart';
import 'package:matjary_admin/core/errors/failures.dart';
import 'package:matjary_admin/features/overview/domain/entities/overview_stats.dart';

enum OverviewStatus { loading, loaded, failure }

class OverviewState extends Equatable {
  const OverviewState({
    this.status = OverviewStatus.loading,
    this.stats,
    this.failure,
    this.isRefreshing = false,
  });

  final OverviewStatus status;
  final OverviewStats? stats;
  final Failure? failure;

  /// A refresh is running while the previous numbers stay on screen.
  final bool isRefreshing;

  OverviewState copyWith({
    OverviewStatus? status,
    OverviewStats? stats,
    Failure? failure,
    bool? isRefreshing,
    bool clearFailure = false,
  }) {
    return OverviewState(
      status: status ?? this.status,
      stats: stats ?? this.stats,
      failure: clearFailure ? null : (failure ?? this.failure),
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [status, stats, failure, isRefreshing];
}
