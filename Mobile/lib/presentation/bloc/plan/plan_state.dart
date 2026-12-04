import 'package:equatable/equatable.dart';
import 'package:trove/models/plan.dart';

abstract class PlanState extends Equatable {
  const PlanState();

  @override
  List<Object?> get props => [];
}

class PlanInitial extends PlanState {}

class PlanLoading extends PlanState {}

class PlanLoaded extends PlanState {
  final List<Plan> plans;
  final bool isDeleting;

  const PlanLoaded({
    required this.plans,
    this.isDeleting = false,
  });

  PlanLoaded copyWith({
    List<Plan>? plans,
    bool? isDeleting,
  }) {
    return PlanLoaded(
      plans: plans ?? this.plans,
      isDeleting: isDeleting ?? this.isDeleting,
    );
  }

  @override
  List<Object?> get props => [plans, isDeleting];
}

class PlanError extends PlanState {
  final String message;
  const PlanError(this.message);

  @override
  List<Object> get props => [message];
}
