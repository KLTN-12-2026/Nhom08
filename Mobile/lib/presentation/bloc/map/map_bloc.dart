import 'package:bloc/bloc.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mp;

import 'package:geolocator/geolocator.dart';
import 'package:trove/models/location.dart';
import 'package:trove/services/mapbox_service.dart';
import 'package:trove/presentation/bloc/map/map_event.dart';
import 'package:trove/presentation/bloc/map/map_state.dart';
import 'package:trove/core/utils/error_message_helper.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  final MapboxService _mapboxService;

  MapBloc({required MapboxService mapboxService})
      : _mapboxService = mapboxService,
        super(MapInitial()) {
    on<MapInitialized>(_onMapInitialized);
    on<LocationUpdated>(_onLocationUpdated);
    on<RouteRequested>(_onRouteRequested);
    on<NavigationStarted>(_onNavigationStarted);
    on<DestinationSelected>(_onDestinationSelected);
  }

  Future<void> _onMapInitialized(
    MapInitialized event,
    Emitter<MapState> emit,
  ) async {
    try {
      final position = await _getCurrentLocation();
      final currentLocation = Location(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      emit(MapLoaded(currentLocation: currentLocation));
    } catch (e) {
      emit(MapError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }

  Future<void> _onLocationUpdated(
    LocationUpdated event,
    Emitter<MapState> emit,
  ) async {
    if (state is MapLoaded) {
      final currentState = state as MapLoaded;
      emit(currentState.copyWith(currentLocation: event.location));
    }
  }

  Future<void> _onRouteRequested(
    RouteRequested event,
    Emitter<MapState> emit,
  ) async {
    if (state is MapLoaded) {
      try {
        // For now, we'll simulate getting route data
        // In a real implementation, you'd call the appropriate Mapbox API
        final route = {
          'distance': 1000.0,
          'duration': 600.0,
          'geometry': 'simulated_route_geometry',
        };
        final currentState = state as MapLoaded;
        emit(currentState.copyWith(route: route));
      } catch (e) {
        emit(MapError(ErrorMessageHelper.getFriendlyMessage(e)));
      }
    }
  }

  Future<void> _onNavigationStarted(
    NavigationStarted event,
    Emitter<MapState> emit,
  ) async {
    if (state is MapLoaded) {
      try {
        final steps = await _mapboxService.getNavigationSteps(
          mp.Point(
              coordinates:
                  mp.Position(event.start.longitude, event.start.latitude)),
          mp.Point(
              coordinates:
                  mp.Position(event.end.longitude, event.end.latitude)),
        );
        final currentState = state as MapLoaded;
        emit(currentState.copyWith(
          navigationSteps: steps,
          isNavigating: true,
        ));
      } catch (e) {
        emit(MapError(ErrorMessageHelper.getFriendlyMessage(e)));
      }
    }
  }

  void _onDestinationSelected(
    DestinationSelected event,
    Emitter<MapState> emit,
  ) {
    if (state is MapLoaded) {
      final currentState = state as MapLoaded;
      emit(currentState.copyWith(selectedLocation: event.location));
    }
  }

  Future<Position> _getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    return await Geolocator.getCurrentPosition();
  }
}
