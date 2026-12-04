part of 'create_plan_bloc.dart';

abstract class CreatePlanEvent extends Equatable {
  const CreatePlanEvent();

  @override
  List<Object?> get props => [];
}

// Activity Group Events
class LoadActivityGroups extends CreatePlanEvent {
  const LoadActivityGroups();
}

class ToggleActivityGroup extends CreatePlanEvent {
  final int groupId;
  const ToggleActivityGroup(this.groupId);

  @override
  List<Object?> get props => [groupId];
}

// Budget Events
class SelectBudget extends CreatePlanEvent {
  final PriceRange? priceRange;
  const SelectBudget(this.priceRange);

  @override
  List<Object?> get props => [priceRange];
}

// Distance Events
class ToggleDistanceFilter extends CreatePlanEvent {
  final bool enabled;
  const ToggleDistanceFilter(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

class UpdateDistance extends CreatePlanEvent {
  final double distance;
  const UpdateDistance(this.distance);

  @override
  List<Object?> get props => [distance];
}

// Location Events
class UseCurrentLocation extends CreatePlanEvent {
  const UseCurrentLocation();
}

class SetDefaultLocation extends CreatePlanEvent {
  const SetDefaultLocation();
}

// Plan Creation Events
class CreatePlan extends CreatePlanEvent {
  const CreatePlan();
}

class SavePlan extends CreatePlanEvent {
  final int? planId;
  final List<dynamic>? selectedPlaces;
  const SavePlan({this.planId, this.selectedPlaces});

  @override
  List<Object?> get props => [planId, selectedPlaces];
}

class ClearCreatedPlan extends CreatePlanEvent {
  const ClearCreatedPlan();
}
