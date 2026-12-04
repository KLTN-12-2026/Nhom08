part of 'create_plan_bloc.dart';

abstract class CreatePlanState extends Equatable {
  const CreatePlanState();

  @override
  List<Object?> get props => [];
}

class CreatePlanInitial extends CreatePlanState {}

class CreatePlanLoaded extends CreatePlanState {
  // Activity Groups
  final List<ActivityGroup> activityGroups;
  final Set<int> selectedActivityGroupIds;
  final bool activitiesLoading;
  final String? activitiesError;

  // Budget
  final PriceRange? selectedBudget;

  // Distance
  final double distance;
  final bool useDistanceFilter;

  // Location
  final double? latitude;
  final double? longitude;
  final String locationStatus;
  final bool fetchingLocation;

  // Plan Creation
  final bool creatingPlan;
  final Plan? createdPlan;

  const CreatePlanLoaded({
    this.activityGroups = const [],
    this.selectedActivityGroupIds = const {},
    this.activitiesLoading = false,
    this.activitiesError,
    this.selectedBudget,
    this.distance = 5.0,
    this.useDistanceFilter = false,
    this.latitude,
    this.longitude,
    this.locationStatus = 'Chưa bật vị trí',
    this.fetchingLocation = false,
    this.creatingPlan = false,
    this.createdPlan,
  });

  CreatePlanLoaded copyWith({
    List<ActivityGroup>? activityGroups,
    Set<int>? selectedActivityGroupIds,
    bool? activitiesLoading,
    String? activitiesError,
    bool clearActivitiesError = false,
    PriceRange? selectedBudget,
    bool clearBudget = false,
    double? distance,
    bool? useDistanceFilter,
    double? latitude,
    double? longitude,
    String? locationStatus,
    bool? fetchingLocation,
    bool? creatingPlan,
    Plan? createdPlan,
    bool clearCreatedPlan = false,
  }) {
    return CreatePlanLoaded(
      activityGroups: activityGroups ?? this.activityGroups,
      selectedActivityGroupIds:
          selectedActivityGroupIds ?? this.selectedActivityGroupIds,
      activitiesLoading: activitiesLoading ?? this.activitiesLoading,
      activitiesError: clearActivitiesError
          ? null
          : (activitiesError ?? this.activitiesError),
      selectedBudget:
          clearBudget ? null : (selectedBudget ?? this.selectedBudget),
      distance: distance ?? this.distance,
      useDistanceFilter: useDistanceFilter ?? this.useDistanceFilter,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationStatus: locationStatus ?? this.locationStatus,
      fetchingLocation: fetchingLocation ?? this.fetchingLocation,
      creatingPlan: creatingPlan ?? this.creatingPlan,
      createdPlan: clearCreatedPlan ? null : (createdPlan ?? this.createdPlan),
    );
  }

  @override
  List<Object?> get props => [
        activityGroups,
        selectedActivityGroupIds,
        activitiesLoading,
        activitiesError,
        selectedBudget,
        distance,
        useDistanceFilter,
        latitude,
        longitude,
        locationStatus,
        fetchingLocation,
        creatingPlan,
        createdPlan,
      ];
}

class CreatePlanError extends CreatePlanState {
  final String message;
  const CreatePlanError(this.message);

  @override
  List<Object?> get props => [message];
}

class PlanCreated extends CreatePlanState {
  final Plan plan;
  const PlanCreated(this.plan);

  @override
  List<Object?> get props => [plan];
}

class PlanSaved extends CreatePlanState {
  final String message;
  const PlanSaved(this.message);

  @override
  List<Object?> get props => [message];
}
