part of 'plan_detail_bloc.dart';

abstract class PlanDetailState extends Equatable {
  const PlanDetailState();

  @override
  List<Object?> get props => [];
}

/// State base có planId để dễ retry / refresh
abstract class PlanDetailBaseState extends PlanDetailState {
  final int planId;

  const PlanDetailBaseState({required this.planId});

  @override
  List<Object?> get props => [planId];
}

class PlanDetailInitial extends PlanDetailState {
  const PlanDetailInitial();
}

class PlanDetailLoading extends PlanDetailBaseState {
  const PlanDetailLoading({required super.planId});
}

class PlanDetailLoaded extends PlanDetailBaseState {
  final Plan plan;
  final DateTime? localScheduledDate;

  const PlanDetailLoaded({
    required super.planId,
    required this.plan,
    required this.localScheduledDate,
  });

  PlanDetailLoaded copyWith({
    Plan? plan,
    DateTime? localScheduledDate,
  }) {
    return PlanDetailLoaded(
      planId: planId,
      plan: plan ?? this.plan,
      localScheduledDate: localScheduledDate ?? this.localScheduledDate,
    );
  }

  @override
  List<Object?> get props => [planId, plan, localScheduledDate];
}

class PlanDetailError extends PlanDetailBaseState {
  final String message;

  const PlanDetailError({
    required super.planId,
    required this.message,
  });

  @override
  List<Object?> get props => [planId, message];
}


