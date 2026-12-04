import 'package:equatable/equatable.dart';
import '../../../models/group_plan.dart';

abstract class GroupPlanState extends Equatable {
  const GroupPlanState();

  @override
  List<Object?> get props => [];
}

class GroupPlanInitial extends GroupPlanState {
  const GroupPlanInitial();
}

class GroupPlanLoading extends GroupPlanState {
  const GroupPlanLoading();
}

class GroupPlanListLoaded extends GroupPlanState {
  final List<GroupPlan> plans;
  final String? actionMessage;

  const GroupPlanListLoaded({
    required this.plans,
    this.actionMessage,
  });

  @override
  List<Object?> get props => [plans, actionMessage];
}

class GroupPlanDetailLoaded extends GroupPlanState {
  final GroupPlan plan;
  final String? actionMessage;

  const GroupPlanDetailLoaded({
    required this.plan,
    this.actionMessage,
  });

  @override
  List<Object?> get props => [plan, actionMessage];
}

class GroupPlanPreviewLoaded extends GroupPlanState {
  final GroupPlan plan;

  const GroupPlanPreviewLoaded(this.plan);

  @override
  List<Object?> get props => [plan];
}

class GroupPlanCreatedSuccess extends GroupPlanState {
  final GroupPlan plan;

  const GroupPlanCreatedSuccess(this.plan);

  @override
  List<Object?> get props => [plan];
}

class GroupPlanError extends GroupPlanState {
  final String message;

  const GroupPlanError(this.message);

  @override
  List<Object?> get props => [message];
}
