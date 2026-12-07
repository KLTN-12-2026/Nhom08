import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mp;

import 'package:trove/core/config/themes/app_colors.dart' as ThemeColors;
import 'package:trove/services/mapbox_service.dart';
import 'package:trove/core/services/service_provider.dart';
import 'package:trove/models/location.dart';
import 'package:trove/models/search_suggestion.dart';
import 'package:trove/presentation/bloc/map/map_bloc.dart';
import 'package:trove/presentation/bloc/map/map_event.dart';
import 'package:trove/presentation/bloc/map/map_state.dart';
import 'package:trove/presentation/screen/location/pick_location/map_box/search_map_page.dart';

class MapBoxHomePage extends StatefulWidget {
  @override
  State<MapBoxHomePage> createState() => _MapBoxHomePageState();
}

class _MapBoxHomePageState extends State<MapBoxHomePage> {
  mp.MapboxMap? mapboxMapController;
  StreamSubscription<Position>? userPositionStream;
  Timer? movementTimer; // reserved for future simulate movement
  final TextEditingController _searchController = TextEditingController();
  mp.Point? _selectedLocation;
  String? _selectedAddress;
  String? _distance;
  // List<mp.Point>? _routePoints;
  Position? _currentPosition;
  List<SearchSuggestion> _searchSuggestions = [];
  late MapBloc _mapBloc;

  double lat = 37.7749;
  double lon = -122.4194;
  double delta = 0.0005;

  get primaryColor => null;

  @override
  void initState() {
    super.initState();
    _mapBloc = BlocProvider.of<MapBloc>(context);
    print('initState ${_mapBloc.state}');
    _mapBloc.add(MapInitialized());
  }

  // void _simulateMovement() { /* reserved for testing */ }

  void _updateMapCamera(double lat, double lon) {
    mapboxMapController?.setCamera(mp.CameraOptions(
      center: mp.Point(coordinates: mp.Position(lon, lat)),
      zoom: 14.0,
    ));
  }

  void _updateMapCameraToShowBothPoints(mp.Point start, mp.Point end) {
    final centerLat = (start.coordinates.lat + end.coordinates.lat) / 2;
    final centerLon = (start.coordinates.lng + end.coordinates.lng) / 2;

    final distance = Geolocator.distanceBetween(
      start.coordinates.lat.toDouble(),
      start.coordinates.lng.toDouble(),
      end.coordinates.lat.toDouble(),
      end.coordinates.lng.toDouble(),
    );

    _distance = distance.toStringAsFixed(2);

    double zoomLevel = 10.0;
    if (distance > 100000) {
      // > 100km
      zoomLevel = 4.0;
    } else if (distance > 50000) {
      // > 50km
      zoomLevel = 8.0;
    } else if (distance > 10000) {
      // > 10km
      zoomLevel = 11.0;
    }

    mapboxMapController?.setCamera(mp.CameraOptions(
      center: mp.Point(coordinates: mp.Position(centerLon, centerLat)),
      zoom: zoomLevel,
    ));
  }

  Future<void> _setupPositionTracking() async {
    try {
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

      final locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      );

      userPositionStream?.cancel();
      userPositionStream =
          Geolocator.getPositionStream(locationSettings: locationSettings)
              .listen((Position? position) {
        if (position != null) {
          setState(() {
            _currentPosition = position;
          });

          // Update the MapBloc with the new location
          _mapBloc.add(LocationUpdated(Location(
            latitude: position.latitude,
            longitude: position.longitude,
          )));

          _updateMapCamera(position.latitude, position.longitude);
        }
      });
    } catch (e) {
      print('Error setting up position tracking: $e');
    }
  }

  // Search handled by SearchSuggestionsScreen; no inline call to MapboxService here

  void _selectSearchResult(SearchSuggestion result) {
    final selectedLocation = Location(
      latitude: result.latitude,
      longitude: result.longitude,
    );

    // Update the MapBloc with the selected location
    _mapBloc.add(DestinationSelected(selectedLocation));

    setState(() {
      _selectedLocation = mp.Point(
        coordinates: mp.Position(
          result.longitude,
          result.latitude,
        ),
      );
      _selectedAddress = result.placeName;
      _searchSuggestions = [];
      _searchController.text = result.placeName;
    });

    _updateMapCamera(result.latitude, result.longitude);
  }

  Future<void> _getDirectionsToSelectedLocation() async {
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a destination first')),
      );
      return;
    }

    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Waiting for current location...')),
      );
      return;
    }

    final startPoint = mp.Point(
      coordinates:
          mp.Position(_currentPosition!.longitude, _currentPosition!.latitude),
    );

    // Update camera to show both points
    _updateMapCameraToShowBothPoints(startPoint, _selectedLocation!);

    // Request route using MapBloc
    _mapBloc.add(RouteRequested(
      Location(
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
      ),
      Location(
        latitude: _selectedLocation!.coordinates.lat.toDouble(),
        longitude: _selectedLocation!.coordinates.lng.toDouble(),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MapBloc, MapState>(
      listener: (context, state) {
        if (state is MapError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        } else if (state is MapLoaded) {
          if (state.route != null &&
              _selectedLocation != null &&
              _currentPosition != null) {
            _drawRoute(state.route!);

            final distance =
                (state.route!['distance'] / 1000).toStringAsFixed(2);
            final duration = (state.route!['duration'] / 60).toStringAsFixed(0);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Distance: ${distance}km, Duration: ${duration} minutes',
                ),
              ),
            );
          }
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            mp.MapWidget(
              onMapCreated: _onMapCreated,
              styleUri: mp.MapboxStyles.DARK,
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: IconButton(
                onPressed: () {
                  if (_currentPosition != null) {
                    _updateMapCamera(_currentPosition!.latitude,
                        _currentPosition!.longitude);
                  }
                },
                icon: Container(
                  decoration: BoxDecoration(
                    color: Colors.white60,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Icon(Icons.my_location),
                ),
              ),
            ),
            Positioned(
              top: 60,
              left: 16,
              right: 16,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SearchSuggestionsScreen(
                        suggestions: _searchSuggestions,
                        onSuggestionSelected: (result) {
                          Navigator.pop(context);
                          _selectSearchResult(result);
                        },
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  decoration: BoxDecoration(
                    color: ThemeColors.blackPrimary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: AbsorbPointer(
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search location...',
                              border: InputBorder.none,
                              hintStyle: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.search,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            BlocBuilder<MapBloc, MapState>(
              builder: (context, state) {
                if (state is MapLoaded && state.selectedLocation != null) {
                  return Positioned(
                    right: 0,
                    left: 0,
                    bottom: 0,
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
                            onPressed: () {
                              if (_currentPosition != null) {
                                _updateMapCamera(_currentPosition!.latitude,
                                    _currentPosition!.longitude);
                              }
                            },
                            icon: Container(
                              decoration: BoxDecoration(
                                color: Colors.white60,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.all(8),
                              child: Icon(Icons.my_location),
                            ),
                          ),
                        ),
                        Card(
                          color: ThemeColors.primaryColor,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_selectedAddress ?? "Selected Location"),
                                Text(_distance ?? "Distance"),
                                SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    ElevatedButton(
                                      onPressed:
                                          _getDirectionsToSelectedLocation,
                                      child: Text('Show Route'),
                                    ),
                                    ElevatedButton(
                                      onPressed: () {
                                        if (_selectedLocation != null &&
                                            _currentPosition != null) {
                                          // Start navigation using MapBloc
                                          _mapBloc.add(NavigationStarted(
                                            Location(
                                              latitude:
                                                  _currentPosition!.latitude,
                                              longitude:
                                                  _currentPosition!.longitude,
                                            ),
                                            Location(
                                              latitude: _selectedLocation!
                                                  .coordinates.lat
                                                  .toDouble(),
                                              longitude: _selectedLocation!
                                                  .coordinates.lng
                                                  .toDouble(),
                                            ),
                                          ));

                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  NavigationScreen(
                                                start: mp.Point(
                                                  coordinates: mp.Position(
                                                    _currentPosition!.longitude,
                                                    _currentPosition!.latitude,
                                                  ),
                                                ),
                                                end: _selectedLocation!,
                                                destinationName:
                                                    _selectedAddress!,
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                      child: Text('Start Navigation'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _drawRoute(Map<String, dynamic> routeData) async {
    final geometry = routeData['geometry'];
    final coordinates = geometry['coordinates'] as List;

    final geoJsonData = {
      "type": "Feature",
      "properties": {},
      "geometry": {
        "type": "LineString",
        "coordinates": coordinates,
      }
    };

    // Remove existing route if any
    try {
      await mapboxMapController?.style.removeStyleLayer("route-layer");
      await mapboxMapController?.style.removeStyleSource("route-source");
    } catch (e) {
      print('No existing route to remove');
    }

    await mapboxMapController?.style.addSource(mp.GeoJsonSource(
      id: "route-source",
      data: jsonEncode(geoJsonData),
    ));

    await mapboxMapController?.style.addLayer(mp.LineLayer(
      id: "route-layer",
      sourceId: "route-source",
      lineColor: Colors.blue.value,
      lineWidth: 3.0,
    ));
  }

  void _onMapCreated(mp.MapboxMap controller) {
    setState(() {
      mapboxMapController = controller;
    });
    mapboxMapController?.location.updateSettings(mp.LocationComponentSettings(
      enabled: true,
      pulsingEnabled: true,
    ));

    // Setup position tracking after map is created
    _setupPositionTracking();
  }

  @override
  void dispose() {
    movementTimer?.cancel();
    userPositionStream?.cancel();
    _searchController.dispose();
    super.dispose();
  }
}

class NavigationScreen extends StatefulWidget {
  final mp.Point start;
  final mp.Point end;
  final String destinationName;

  const NavigationScreen({
    Key? key,
    required this.start,
    required this.end,
    required this.destinationName,
  }) : super(key: key);

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final MapboxService _mapboxService = serviceProvider.mapboxService;
  mp.MapboxMap? mapboxMapController;
  List<Map<String, dynamic>> _steps = [];
  String? _currentStep;
  int _currentStepIndex = 0;
  double? _distance;
  double? _duration;
  late MapBloc _mapBloc;

  @override
  void initState() {
    super.initState();
    _mapBloc = BlocProvider.of<MapBloc>(context);
    _loadNavigationData();
  }

  Future<void> _loadNavigationData() async {
    // Use the BLoC state to get navigation data if available
    final state = _mapBloc.state;
    if (state is MapLoaded && state.navigationSteps != null) {
      _processNavigationData(state.navigationSteps!);
    } else {
      // Fallback to direct service call if not available in BLoC
      final result = await _mapboxService.getNavigationSteps(
        widget.start,
        widget.end,
      );

      if (result != null) {
        _processNavigationData(result);
      }
    }
  }

  void _processNavigationData(dynamic data) {
    List<Map<String, dynamic>> steps;
    if (data is List<Map<String, dynamic>>) {
      steps = data;
    } else if (data is Map<String, dynamic> && data['steps'] != null) {
      steps = List<Map<String, dynamic>>.from(data['steps']);
    } else {
      steps = [];
    }

    setState(() {
      _steps = steps;
      _distance = steps.isNotEmpty ? (steps.first['distance'] ?? 0) / 1000 : 0;
      _duration = steps.isNotEmpty ? (steps.first['duration'] ?? 0) / 60 : 0;
      _currentStep = _steps.isNotEmpty
          ? _steps[0]['instruction'] ?? 'No steps available'
          : 'No steps available';
    });

    // Note: We don't have geometry data in the new format, so we skip drawing route
  }

  void _nextStep() {
    if (_currentStepIndex < _steps.length - 1) {
      setState(() {
        _currentStepIndex++;
        _currentStep = _steps[_currentStepIndex]['instruction'] ??
            'No instruction available';
      });
    }
  }

  void _previousStep() {
    if (_currentStepIndex > 0) {
      setState(() {
        _currentStepIndex--;
        _currentStep = _steps[_currentStepIndex]['instruction'] ??
            'No instruction available';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MapBloc, MapState>(
      listener: (context, state) {
        if (state is MapError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        } else if (state is MapLoaded &&
            state.navigationSteps != null &&
            state.isNavigating) {
          _processNavigationData(state.navigationSteps!);
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            mp.MapWidget(
              styleUri: mp.MapboxStyles.LIGHT,
              onMapCreated: (controller) {
                mapboxMapController = controller;
                mapboxMapController?.location.updateSettings(
                  mp.LocationComponentSettings(
                    enabled: true,
                    pulsingEnabled: true,
                  ),
                );
              },
            ),
            Positioned(
              top: 40,
              left: 16,
              right: 16,
              child: Container(
                decoration: BoxDecoration(
                  color: ThemeColors.primaryColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'To: ${widget.destinationName}',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    if (_distance != null && _duration != null)
                      Text(
                        'Distance: ${_distance!.toStringAsFixed(2)} km\n'
                        'Duration: ${_duration!.toStringAsFixed(0)} minutes',
                      ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _currentStep ?? 'Loading...',
                        style: TextStyle(fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            icon: Icon(Icons.arrow_back),
                            onPressed:
                                _currentStepIndex > 0 ? _previousStep : null,
                          ),
                          Text(
                            'Step ${_currentStepIndex + 1} of ${_steps.length}',
                            style: TextStyle(fontSize: 16),
                          ),
                          IconButton(
                            icon: Icon(Icons.arrow_forward),
                            onPressed: _currentStepIndex < _steps.length - 1
                                ? _nextStep
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
