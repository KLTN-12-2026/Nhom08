import 'package:equatable/equatable.dart';

abstract class PlanEvent extends Equatable {
  const PlanEvent();

  @override
  List<Object> get props => [];
}

class GetPlans extends PlanEvent {
  final bool isRefresh;
  const GetPlans({this.isRefresh = false});

  @override
  List<Object> get props => [isRefresh];
}

class DeletePlan extends PlanEvent {
  final int planId;
  const DeletePlan(this.planId);

  @override
  List<Object> get props => [planId];
}
