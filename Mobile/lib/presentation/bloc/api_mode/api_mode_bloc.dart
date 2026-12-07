import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trove/core/config/api_mode.dart';
import 'package:trove/core/services/service_provider.dart';

part 'api_mode_event.dart';
part 'api_mode_state.dart';

/// BLoC quản lý API mode của app
class ApiModeBloc extends Bloc<ApiModeEvent, ApiModeState> {
  final SharedPreferences _prefs;
  static const String _prefsKey = 'api_mode';

  ApiModeBloc({required SharedPreferences prefs})
      : _prefs = prefs,
        super(ApiModeInitial(
            currentMode: ApiMode.production,
            baseUrl: ApiMode.production.baseUrl)) {
    on<ApiModeInitialize>(_onInitialize);
    on<ApiModeSwitch>(_onSwitch);
    on<ApiModeDetectFromUrl>(_onDetectFromUrl);
  }

  /// Khởi tạo API mode từ SharedPreferences hoặc detect từ URL
  Future<void> _onInitialize(
    ApiModeInitialize event,
    Emitter<ApiModeState> emit,
  ) async {
    try {
      final savedMode = _prefs.getString(_prefsKey);
      ApiMode mode;

      if (savedMode != null) {
        // Load từ SharedPreferences
        mode = ApiMode.values.firstWhere(
          (m) => m.name == savedMode,
          orElse: () => ApiMode.production,
        );
      } else {
        // Fresh debug installs use the local API by default.
        mode = kDebugMode ? ApiMode.local : ApiMode.production;
      }

      final appliedBaseUrl = _applyApiMode(mode);
      emit(ApiModeLoaded(currentMode: mode, baseUrl: appliedBaseUrl));
    } catch (e) {
      emit(ApiModeError(
        currentMode: ApiMode.production,
        baseUrl: ApiMode.production.baseUrl,
        message: e.toString(),
      ));
    }
  }

  /// Switch giữa các API modes (production → dev → local → production)
  Future<void> _onSwitch(
    ApiModeSwitch event,
    Emitter<ApiModeState> emit,
  ) async {
    try {
      final currentMode = state.currentMode;
      final currentIndex = ApiMode.values.indexOf(currentMode);
      final nextIndex = (currentIndex + 1) % ApiMode.values.length;
      final newMode = ApiMode.values[nextIndex];

      await _saveApiMode(newMode);
      final appliedBaseUrl = _applyApiMode(newMode);
      emit(ApiModeLoaded(currentMode: newMode, baseUrl: appliedBaseUrl));
    } catch (e) {
      emit(ApiModeError(
        currentMode: state.currentMode,
        baseUrl: state.baseUrl,
        message: e.toString(),
      ));
    }
  }

  /// Detect API mode từ base URL
  Future<void> _onDetectFromUrl(
    ApiModeDetectFromUrl event,
    Emitter<ApiModeState> emit,
  ) async {
    try {
      final mode = _detectApiModeFromUrl(event.baseUrl);
      await _saveApiMode(mode);
      final appliedBaseUrl = _applyApiMode(mode);
      emit(ApiModeLoaded(currentMode: mode, baseUrl: appliedBaseUrl));
    } catch (e) {
      emit(ApiModeError(
        currentMode: state.currentMode,
        baseUrl: state.baseUrl,
        message: e.toString(),
      ));
    }
  }

  /// Detect API mode từ base URL
  ApiMode _detectApiModeFromUrl(String baseUrl) {
    final url = baseUrl.toLowerCase();

    // Local mode: localhost, 127.0.0.1, 10.0.2.2
    if (url.contains('localhost') ||
        url.contains('127.0.0.1') ||
        url.contains('10.0.2.2')) {
      return ApiMode.local;
    }

    // Dev mode: staging, test, dev, bedev
    if (url.contains('staging') ||
        url.contains('test') ||
        url.contains('dev') ||
        url.contains('bedev')) {
      return ApiMode.dev;
    }

    // Production mode (default)
    return ApiMode.production;
  }

  /// Lưu API mode vào SharedPreferences
  Future<void> _saveApiMode(ApiMode mode) async {
    try {
      await _prefs.setString(_prefsKey, mode.name);
    } catch (e) {
      // Log error nhưng không throw để không làm gián đoạn flow
      print('❌ ApiModeBloc: Error saving API mode: $e');
    }
  }

  /// Áp dụng API mode mới bằng cách cập nhật ApiClient baseUrl
  String _applyApiMode(ApiMode mode) {
    try {
      // Cập nhật baseUrl trong ApiClient thông qua ServiceProvider
      final baseUrl = mode.baseUrl;
      serviceProvider.apiClient.updateBaseUrl(baseUrl);

      return baseUrl;
    } catch (e) {
      print('❌ ApiModeBloc: Error applying API mode: $e');
      return mode.baseUrl;
    }
  }
}
