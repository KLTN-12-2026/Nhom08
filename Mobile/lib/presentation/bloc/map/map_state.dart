import 'package:trove/models/location.dart';

abstract class MapState {}

class MapInitial extends MapState {}

class MapLoaded extends MapState {
  final Location? currentLocation;
  final Location? selectedLocation;
  final Map<String, dynamic>? route;
  final Map<String, dynamic>? navigationSteps;
  final bool isNavigating;

  MapLoaded({
    this.currentLocation,
    this.selectedLocation,
    this.route,
    this.navigationSteps,
    this.isNavigating = false,
  });

  MapLoaded copyWith({
    Location? currentLocation,
    Location? selectedLocation,
    Map<String, dynamic>? route,
    Map<String, dynamic>? navigationSteps,
    bool? isNavigating,
  }) {
    return MapLoaded(
      currentLocation: currentLocation ?? this.currentLocation,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      route: route ?? this.route,
      navigationSteps: navigationSteps ?? this.navigationSteps,
      isNavigating: isNavigating ?? this.isNavigating,
    );
  }
}

class MapError extends MapState {
  final String message;

  MapError(this.message);
}
