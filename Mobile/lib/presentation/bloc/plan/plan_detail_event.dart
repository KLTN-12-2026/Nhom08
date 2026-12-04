part of 'plan_detail_bloc.dart';

abstract class PlanDetailEvent extends Equatable {
  const PlanDetailEvent();

  @override
  List<Object?> get props => [];
}

class PlanDetailStarted extends PlanDetailEvent {
  final int planId;

  const PlanDetailStarted(this.planId);

  @override
  List<Object?> get props => [planId];
}

class PlanDetailRefreshed extends PlanDetailEvent {
  const PlanDetailRefreshed();
}

class PlanDetailScheduleUpdated extends PlanDetailEvent {
  final DateTime scheduledDate;

  const PlanDetailScheduleUpdated(this.scheduledDate);

  @override
  List<Object?> get props => [scheduledDate];
}


