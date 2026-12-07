import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:trove/services/serpapi_service.dart';
import 'package:trove/core/config/serpapi_config.dart';
import 'package:trove/core/services/service_provider.dart';
import 'google_map_search_event.dart';
import 'google_map_search_state.dart';

/// Bloc để xử lý tìm kiếm Google Maps thông qua SerpAPI
class GoogleMapSearchBloc
    extends Bloc<GoogleMapSearchEvent, GoogleMapSearchState> {
  final SerpApiService _serpApiService;
  Timer? _debounceTimer;

  GoogleMapSearchBloc({required SerpApiService serpApiService})
      : _serpApiService = serpApiService,
        super(const GoogleMapSearchInitial()) {
    on<GoogleMapSearchQueryChanged>(_onSearchQueryChanged);
    on<GoogleMapSearchRequested>(_onSearchRequested);
    on<GoogleMapSearchPlacesRequested>(_onSearchPlacesRequested);
    on<GoogleMapSearchReset>(_onSearchReset);
    on<SearchExpandedToggled>(_onSearchExpandedToggled);
    on<KeywordSelected>(_onKeywordSelected);
    on<LocationRequested>(_onLocationRequested);
    on<CurrentLocationUpdated>(_onCurrentLocationUpdated);
    on<LocationLoadingChanged>(_onLocationLoadingChanged);
    on<SearchTextChanged>(_onSearchTextChanged);
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }

  /// Xử lý khi query thay đổi (với debounce)
  Future<void> _onSearchQueryChanged(
    GoogleMapSearchQueryChanged event,
    Emitter<GoogleMapSearchState> emit,
  ) async {
    // Hủy timer cũ nếu có
    _debounceTimer?.cancel();

    // Nếu query rỗng, reset về initial nhưng giữ UI state
    if (event.query.isEmpty) {
      emit(GoogleMapSearchInitial(
        isSearchExpanded: state.isSearchExpanded,
        selectedKeyword: null,
        currentAddress: state.currentAddress,
        isLoadingAddress: state.isLoadingAddress,
        currentLatitude: state.currentLatitude,
        currentLongitude: state.currentLongitude,
        searchText: '',
      ));
      return;
    }

    // Debounce: đợi 500ms trước khi search
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      add(GoogleMapSearchRequested(
        query: event.query,
        location: event.location,
        hl: event.hl ?? SerpApiConfig.defaultHl,
        gl: event.gl ?? SerpApiConfig.defaultGl,
        googleDomain: event.googleDomain ?? SerpApiConfig.defaultGoogleDomain,
        latitude: event.latitude,
        longitude: event.longitude,
        cr: event.cr ?? SerpApiConfig.defaultCr,
        lr: event.lr ?? SerpApiConfig.defaultLr,
        apiKey: event.apiKey,
      ));
    });
  }

  /// Xử lý tìm kiếm
  Future<void> _onSearchRequested(
    GoogleMapSearchRequested event,
    Emitter<GoogleMapSearchState> emit,
  ) async {
    emit(GoogleMapSearchLoading(
      isSearchExpanded: state.isSearchExpanded,
      selectedKeyword: state.selectedKeyword,
      currentAddress: state.currentAddress,
      isLoadingAddress: state.isLoadingAddress,
      currentLatitude: event.latitude ?? state.currentLatitude,
      currentLongitude: event.longitude ?? state.currentLongitude,
      searchText: event.query,
    ));

    try {
      final result = await _serpApiService.search(
        SerpApiSearchRequest(
          query: event.query,
          location: event.location,
          hl: event.hl ?? SerpApiConfig.defaultHl,
          gl: event.gl ?? SerpApiConfig.defaultGl,
          googleDomain: event.googleDomain ?? SerpApiConfig.defaultGoogleDomain,
          latitude: event.latitude,
          longitude: event.longitude,
          cr: event.cr ?? SerpApiConfig.defaultCr,
          lr: event.lr ?? SerpApiConfig.defaultLr,
          apiKey: event.apiKey,
        ),
      );

      // Lấy danh sách places nếu có
      List<Map<String, dynamic>> places = [];
      if (result.containsKey('local_results') &&
          result['local_results'] is Map &&
          result['local_results']['places'] is List) {
        places = List<Map<String, dynamic>>.from(
          result['local_results']['places'],
        );
      }

      emit(GoogleMapSearchSuccess(
        searchResult: result,
        places: places,
        isSearchExpanded: state.isSearchExpanded,
        selectedKeyword: state.selectedKeyword,
        currentAddress: state.currentAddress,
        isLoadingAddress: state.isLoadingAddress,
        currentLatitude: state.currentLatitude,
        currentLongitude: state.currentLongitude,
        searchText: state.searchText,
      ));
    } catch (e) {
      emit(GoogleMapSearchError(
        'Lỗi tìm kiếm: ${e.toString()}',
        isSearchExpanded: state.isSearchExpanded,
        selectedKeyword: state.selectedKeyword,
        currentAddress: state.currentAddress,
        isLoadingAddress: state.isLoadingAddress,
        currentLatitude: state.currentLatitude,
        currentLongitude: state.currentLongitude,
        searchText: state.searchText,
      ));
      print('❌ GoogleMapSearchBloc error: ${e.toString()}');
    }
  }

  /// Xử lý tìm kiếm địa điểm
  Future<void> _onSearchPlacesRequested(
    GoogleMapSearchPlacesRequested event,
    Emitter<GoogleMapSearchState> emit,
  ) async {
    emit(GoogleMapSearchLoading(
      isSearchExpanded: state.isSearchExpanded,
      selectedKeyword: state.selectedKeyword,
      currentAddress: state.currentAddress,
      isLoadingAddress: state.isLoadingAddress,
      currentLatitude: event.latitude ?? state.currentLatitude,
      currentLongitude: event.longitude ?? state.currentLongitude,
      searchText: event.query,
    ));

    try {
      final places = await _serpApiService.searchPlaces(
        query: event.query,
        location: event.location,
        hl: event.hl ?? SerpApiConfig.defaultHl,
        gl: event.gl ?? SerpApiConfig.defaultGl,
        googleDomain: event.googleDomain ?? SerpApiConfig.defaultGoogleDomain,
        latitude: event.latitude,
        longitude: event.longitude,
        cr: event.cr ?? SerpApiConfig.defaultCr,
        lr: event.lr ?? SerpApiConfig.defaultLr,
        apiKey: event.apiKey,
      );

      emit(GoogleMapSearchPlacesSuccess(
        places: places,
        isSearchExpanded: state.isSearchExpanded,
        selectedKeyword: state.selectedKeyword,
        currentAddress: state.currentAddress,
        isLoadingAddress: state.isLoadingAddress,
        currentLatitude: state.currentLatitude,
        currentLongitude: state.currentLongitude,
        searchText: state.searchText,
      ));
    } catch (e) {
      emit(GoogleMapSearchError(
        'Lỗi tìm kiếm địa điểm: ${e.toString()}',
        isSearchExpanded: state.isSearchExpanded,
        selectedKeyword: state.selectedKeyword,
        currentAddress: state.currentAddress,
        isLoadingAddress: state.isLoadingAddress,
        currentLatitude: state.currentLatitude,
        currentLongitude: state.currentLongitude,
        searchText: state.searchText,
      ));
    }
  }

  /// Reset search
  void _onSearchReset(
    GoogleMapSearchReset event,
    Emitter<GoogleMapSearchState> emit,
  ) {
    _debounceTimer?.cancel();
    emit(state.copyWith(
      clearSelectedKeyword: true,
      clearSearchText: true,
    ));
  }

  /// Toggle search expanded
  void _onSearchExpandedToggled(
    SearchExpandedToggled event,
    Emitter<GoogleMapSearchState> emit,
  ) {
    emit(state.copyWith(isSearchExpanded: !state.isSearchExpanded));
  }

  /// Keyword selected
  void _onKeywordSelected(
    KeywordSelected event,
    Emitter<GoogleMapSearchState> emit,
  ) {
    emit(state.copyWith(
      selectedKeyword: event.keyword,
      searchText: event.keyword ?? '',
      clearSelectedKeyword: event.keyword == null,
      clearSearchText: event.keyword == null,
    ));
  }

  /// Request current location
  Future<void> _onLocationRequested(
    LocationRequested event,
    Emitter<GoogleMapSearchState> emit,
  ) async {
    emit(state.copyWith(isLoadingAddress: true));

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        emit(state.copyWith(isLoadingAddress: false));
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        emit(state.copyWith(isLoadingAddress: false));
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      // Lấy địa chỉ từ tọa độ
      String? address;
      try {
        address = await serviceProvider.mapboxService
            .getAddressFromCoordinates(position.longitude, position.latitude);
      } catch (e) {
        print('❌ Error getting address: $e');
      }

      emit(state.copyWith(
        currentLatitude: position.latitude,
        currentLongitude: position.longitude,
        currentAddress: address,
        isLoadingAddress: false,
      ));
    } catch (e) {
      print('❌ Error getting location: $e');
      emit(state.copyWith(isLoadingAddress: false));
    }
  }

  /// Current location updated
  void _onCurrentLocationUpdated(
    CurrentLocationUpdated event,
    Emitter<GoogleMapSearchState> emit,
  ) {
    emit(state.copyWith(
      currentLatitude: event.latitude,
      currentLongitude: event.longitude,
      currentAddress: event.address,
    ));
  }

  /// Location loading changed
  void _onLocationLoadingChanged(
    LocationLoadingChanged event,
    Emitter<GoogleMapSearchState> emit,
  ) {
    emit(state.copyWith(isLoadingAddress: event.isLoading));
  }

  /// Search text changed
  void _onSearchTextChanged(
    SearchTextChanged event,
    Emitter<GoogleMapSearchState> emit,
  ) {
    // Clear selected keyword nếu text không khớp
    final shouldClearKeyword =
        state.selectedKeyword != null && event.text != state.selectedKeyword;

    emit(state.copyWith(
      searchText: event.text,
      clearSelectedKeyword: shouldClearKeyword || event.text.isEmpty,
    ));
  }
}
