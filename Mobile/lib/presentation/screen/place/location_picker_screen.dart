import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mp;

import '../../../core/config/themes/app_colors.dart';
import '../../../core/services/service_provider.dart';
import '../../../services/mapbox_service.dart';
import '../../widgets/snackbar/app_snack.dart';

class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  mp.MapboxMap? mapboxMapController;
  StreamSubscription<Position>? userPositionStream;
  Position? _currentPosition;
  mp.Point? _selectedLocation;
  String? _selectedAddress;
  late final MapboxService _mapboxService;
  bool _hasLocationPermission = false;
  bool _isRequestingPermission = false;

  @override
  void initState() {
    super.initState();
    _mapboxService = serviceProvider.mapboxService;
    _setupPositionTracking();
  }

  @override
  void dispose() {
    userPositionStream?.cancel();
    super.dispose();
  }

  Future<void> _setupPositionTracking() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await _showEnableLocationServicesDialog();
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await _requestPermission();
        permission = await Geolocator.checkPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        await _showPermissionPermanentlyDeniedDialog();
        return;
      }

      setState(() {
        _hasLocationPermission = permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always;
      });

      if (!_hasLocationPermission) return;

      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = position;
      });

      _updateMapCamera(position.latitude, position.longitude);
    } catch (e) {
      print('Error setting up position tracking: $e');
      context.error('Lỗi GPS: $e');
    }
  }

  Future<void> _requestPermission() async {
    if (_isRequestingPermission) return;
    setState(() {
      _isRequestingPermission = true;
    });
    try {
      final permission = await Geolocator.requestPermission();
      setState(() {
        _hasLocationPermission = permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always;
      });
      if (_hasLocationPermission) {
        await _setupPositionTracking();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRequestingPermission = false;
        });
      }
    }
  }

  Future<void> _showEnableLocationServicesDialog() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bật dịch vụ vị trí'),
        content: const Text('Vui lòng bật GPS để sử dụng bản đồ.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Geolocator.openLocationSettings();
            },
            child: const Text('Mở cài đặt'),
          ),
        ],
      ),
    );
  }

  Future<void> _showPermissionPermanentlyDeniedDialog() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quyền vị trí bị từ chối'),
        content: const Text(
            'Bạn đã từ chối quyền vị trí vĩnh viễn. Hãy mở cài đặt để cấp quyền cho ứng dụng.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Geolocator.openAppSettings();
            },
            child: const Text('Mở cài đặt'),
          ),
        ],
      ),
    );
  }

  void _updateMapCamera(double lat, double lon) {
    mapboxMapController?.setCamera(mp.CameraOptions(
      center: mp.Point(coordinates: mp.Position(lon, lat)),
      zoom: 15.0,
    ));
  }

  void _onMapTap(mp.MapContentGestureContext context) async {
    final point = context.point;
    setState(() {
      _selectedLocation = point;
    });

    // Lấy địa chỉ từ tọa độ
    try {
      final address = await _mapboxService.getAddressFromCoordinates(
        point.coordinates.lng.toDouble(),
        point.coordinates.lat.toDouble(),
      );
      setState(() {
        _selectedAddress = address;
      });
    } catch (e) {
      print('Error getting address: $e');
    }
  }

  void _confirmSelection() {
    if (_selectedLocation != null) {
      Navigator.pop(context, {
        'latitude': _selectedLocation!.coordinates.lat.toDouble(),
        'longitude': _selectedLocation!.coordinates.lng.toDouble(),
        'address': _selectedAddress,
      });
    } else {
      context.error('Vui lòng chọn một vị trí trên bản đồ');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chọn vị trí'),
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _confirmSelection,
            child: const Text(
              'Xác nhận',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          if (_hasLocationPermission)
            mp.MapWidget(
              onMapCreated: _onMapCreated,
              styleUri: mp.MapboxStyles.OUTDOORS,
              onTapListener: _onMapTap,
              onStyleLoadedListener: (e) {
                print('[Mapbox] Style loaded: ${e.timeInterval}');
              },

              // Log khi map render đầy đủ tiles
              onMapLoadedListener: (e) {
                print('[Mapbox] Map loaded: ${e.timeInterval}');
              },

              // Log khi lỗi nạp map/style/tiles/glyphs...
              onMapLoadErrorListener: (err) {
                print('[Mapbox][LoadError] type=${err.type} msg=${err.message} '
                    'sourceId=${err.sourceId} tileId=${err.tileId}');
                context.error('Map load error: ${err.message}');
              },

              // Log request tài nguyên (URL tiles/glyphs...), hữu ích để soi network
              onResourceRequestListener: (ev) {
                final res = ev.response;
                print('[Mapbox][Resource] url=${ev.request.url} '
                    'kind=${ev.request.kind} source=${ev.dataSource} '
                    'statusErr=${res?.error?.message}');
              },

              // Log tiến trình nạp các phần của style (style/sprite/sources)
              onStyleDataLoadedListener: (e) {
                print(
                    '[Mapbox] Style data loaded: ${e.type} at ${e.timeInterval}');
              },
            )
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Ứng dụng cần quyền truy cập vị trí để hiển thị bản đồ và chọn vị trí.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed:
                          _isRequestingPermission ? null : _requestPermission,
                      icon: const Icon(Icons.my_location),
                      label: Text(_isRequestingPermission
                          ? 'Đang yêu cầu...'
                          : 'Cấp quyền vị trí'),
                    ),
                  ],
                ),
              ),
            ),

          // Center marker
          const Center(
            child: Icon(
              Icons.location_on,
              color: Colors.red,
              size: 40,
            ),
          ),

          // Current location button
          Positioned(
            right: 16,
            bottom: 100,
            child: FloatingActionButton(
              onPressed: () {
                if (_currentPosition != null) {
                  _updateMapCamera(
                      _currentPosition!.latitude, _currentPosition!.longitude);
                }
              },
              backgroundColor: primaryColor,
              child: const Icon(Icons.my_location, color: Colors.white),
            ),
          ),

          // Selected location info
          if (_selectedLocation != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.location_on, color: primaryColor, size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Vị trí đã chọn:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_selectedAddress != null)
                      Text(
                        _selectedAddress!,
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      'Lat: ${_selectedLocation!.coordinates.lat.toStringAsFixed(6)}, '
                      'Lng: ${_selectedLocation!.coordinates.lng.toStringAsFixed(6)}',
                      style: TextStyle(
                        color: textTertiary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _onMapCreated(mp.MapboxMap controller) {
    setState(() {
      mapboxMapController = controller;
    });

    mapboxMapController?.location.updateSettings(mp.LocationComponentSettings(
      enabled: true,
      pulsingEnabled: true,
    ));
  }
}
