// lib/presentation/bloc/place/place_bloc.dart
import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';
import 'package:trove/presentation/screen/place/widgets/filter/filter_model.dart';
import '../../../services/place_service.dart';
import '../../../services/favorite_service.dart';
import '../../../services/activity_service.dart';
import '../../../services/place_filter_service.dart';
import '../../../models/place.dart';
import '../../../models/category.dart';
import '../../../core/utils/error_message_helper.dart';

part 'place_event.dart';
part 'place_state.dart';

class PlaceBloc extends Bloc<PlaceEvent, PlaceState> {
  final PlaceService _placeService;
  final FavoriteService _favoriteService;
  final CategoryService _categoryService;
  final PlaceFilterService _placeFilterService;
  final bool isMyPlace;
  Timer? _debounceTimer;
  Timer? _searchDebounceTimer;

  PlaceBloc({
    required PlaceService placeService,
    required FavoriteService favoriteService,
    required CategoryService categoryService,
    required PlaceFilterService placeFilterService,
    this.isMyPlace = false,
  })  : _placeService = placeService,
        _favoriteService = favoriteService,
        _categoryService = categoryService,
        _placeFilterService = placeFilterService,
        super(PlaceInitial()) {
    on<PlacesRequested>(_onPlacesRequested);
    on<PlacesLoadMore>(_onPlacesLoadMore);
    on<PlacesRefreshed>(_onPlacesRefreshed);
    on<PlaceSearchCleared>(_onPlaceSearchCleared);
    on<CategoriesRequested>(_onCategoriesRequested);
    on<CategorySelected>(_onCategorySelected);
    on<LocationRequested>(_onLocationRequested);
    on<SearchChanged>(_onSearchChanged);

    on<FilterApplied>(_onFilterApplied);
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    _searchDebounceTimer?.cancel();
    return super.close();
  }

  static const int _pageSize = 50;
  int _currentPage = 1;
  List<Place> _currentPlaces = [];
  bool _hasMore = true;
  bool _isLoadingMore = false;
  List<Category>? _cachedCategories;
  FilterOptions? _activeFilters;

  Future<void> _onPlacesRequested(
    PlacesRequested event,
    Emitter<PlaceState> emit,
  ) async {
    final previousState = state;
    final filters = _activeFilters;

    // ✅ Đơn giản hóa: lấy searchQuery từ event hoặc previous state
    final searchQuery = event.search ??
        (previousState is PlacesLoaded ? previousState.searchQuery : null);

    // ✅ Đơn giản hóa: lấy categories từ previous state hoặc cache
    final availableCategories = previousState is PlacesLoaded
        ? previousState.categories
        : _cachedCategories;

    // ✅ Emit loading state
    if (previousState is PlacesLoaded) {
      emit(previousState.copyWith(isLoadingPlaces: true));
    } else {
      emit(PlaceLoading());
    }

    _isLoadingMore = false;

    try {
      _currentPage = event.page;

      final places = await _fetchPlaces(
        page: event.page,
        categoryId: filters == null ? event.categoryId : null,
        search: searchQuery,
        filters: filters,
      );

      _currentPlaces = places;
      _hasMore = places.length >= _pageSize;

      final query = _placeFilterService.buildFilterQuery(
        filters: filters,
        fallbackCategoryId: filters == null ? event.categoryId : null,
      );

      // ✅ Đơn giản hóa: categoryId từ filter hoặc event
      final categoryId = query.primaryCategoryId ?? event.categoryId;

      // ✅ Preserve selectedCategoryId: ưu tiên event.categoryId, sau đó previousState.selectedCategoryId, cuối cùng là categoryId
      final selectedCategoryId = event.categoryId ??
          (previousState is PlacesLoaded
              ? previousState.selectedCategoryId
              : null) ??
          categoryId;

      emit(PlacesLoaded(
        places: _currentPlaces,
        searchQuery: searchQuery,
        categoryId: categoryId,
        selectedCategoryId: selectedCategoryId,
        hasMore: _hasMore,
        isLoadingPlaces: false,
        categories: availableCategories ?? _cachedCategories,
        isLoadingCategories: previousState is PlacesLoaded
            ? previousState.isLoadingCategories
            : null,
        categoryError:
            previousState is PlacesLoaded ? previousState.categoryError : null,
        userLat: query.latitude ??
            (previousState is PlacesLoaded ? previousState.userLat : null),
        userLng: query.longitude ??
            (previousState is PlacesLoaded ? previousState.userLng : null),
        activeFilters: filters,
      ));
    } catch (e) {
      print('❌ PlaceBloc: PlacesRequested error: $e');
      emit(PlaceError(message: ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }

  Future<void> _onPlacesLoadMore(
    PlacesLoadMore event,
    Emitter<PlaceState> emit,
  ) async {
    if (!_hasMore || _isLoadingMore) return;

    _isLoadingMore = true;

    // Emit loading state to update UI
    final currentState = state;
    if (currentState is PlacesLoaded) {
      emit(currentState.copyWith(isLoadingMore: true));
    }

    try {
      final nextPage = _currentPage + 1;

      final filters = _activeFilters;
      final searchQuery = event.search ??
          (currentState is PlacesLoaded ? currentState.searchQuery : null);

      final newPlaces = await _fetchPlaces(
        page: nextPage,
        categoryId: filters == null
            ? (event.categoryId ??
                (currentState is PlacesLoaded ? currentState.categoryId : null))
            : null,
        search: searchQuery,
        filters: filters,
      );

      _currentPage = nextPage;
      _currentPlaces = [..._currentPlaces, ...newPlaces];
      _hasMore = newPlaces.length >= _pageSize;

      if (currentState is PlacesLoaded) {
        emit(currentState.copyWith(
          places: _currentPlaces,
          hasMore: _hasMore,
          isLoadingMore: false,
          isLoadingPlaces: false,
          searchQuery: searchQuery,
        ));
      } else {
        emit(PlacesLoaded(
          places: _currentPlaces,
          hasMore: _hasMore,
          searchQuery: searchQuery,
          categories: currentState is PlacesLoaded
              ? currentState.categories
              : _cachedCategories,
        ));
      }
    } catch (e) {
      print('❌ PlaceBloc: PlacesLoadMore error: $e');
      emit(PlaceError(message: ErrorMessageHelper.getFriendlyMessage(e)));
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> _onPlacesRefreshed(
    PlacesRefreshed event,
    Emitter<PlaceState> emit,
  ) async {
    // Reload places from first page
    final currentState = state;
    int? categoryId;
    String? searchQuery;
    if (currentState is PlacesLoaded) {
      searchQuery = currentState.searchQuery;
      if (_activeFilters == null) {
        categoryId = currentState.selectedCategoryId ?? currentState.categoryId;
      }
    }
    add(PlacesRequested(
      page: 1,
      categoryId: categoryId,
      search: searchQuery,
    ));
  }

  Future<void> _onPlaceSearchCleared(
    PlaceSearchCleared event,
    Emitter<PlaceState> emit,
  ) async {
    // Reload places without search filter
    add(const PlacesRequested());
  }

  Future<void> _onCategoriesRequested(
    CategoriesRequested event,
    Emitter<PlaceState> emit,
  ) async {
    final currentState = state;
    if (currentState is PlacesLoaded) {
      emit(PlacesLoaded(
        places: currentState.places,
        searchQuery: currentState.searchQuery,
        categoryId: currentState.categoryId,
        hasMore: currentState.hasMore,
        isLoadingCategories: true,
      ));
    } else {
      emit(PlaceLoadingCategories());
    }

    try {
      final categories = await _categoryService.getCategories();
      _cachedCategories = categories;
      final currentState = state;
      if (currentState is PlacesLoaded) {
        // Merge categories into existing PlacesLoaded state
        emit(PlacesLoaded(
          places: currentState.places,
          searchQuery: currentState.searchQuery,
          categoryId: currentState.categoryId,
          selectedCategoryId: currentState.selectedCategoryId ??
              currentState.categoryId, // Preserve or sync selectedCategoryId
          hasMore: currentState.hasMore,
          categories: categories,
          isLoadingCategories: false,
        ));
      } else {
        emit(PlaceCategoriesLoaded(categories: categories));
      }
    } catch (e) {
      final currentState = state;
      if (currentState is PlacesLoaded) {
        emit(PlacesLoaded(
          places: currentState.places,
          searchQuery: currentState.searchQuery,
          categoryId: currentState.categoryId,
          hasMore: currentState.hasMore,
          categoryError: e.toString(),
          isLoadingCategories: false,
        ));
      } else {
        emit(PlaceCategoriesError(message: e.toString()));
      }
    }
  }

  Future<void> _onCategorySelected(
    CategorySelected event,
    Emitter<PlaceState> emit,
  ) async {
    final currentState = state;
    _activeFilters = null;

    if (currentState is PlacesLoaded) {
      // Emit state ngay lập tức với selectedCategoryId mới để UI update ngay
      PlacesLoaded newState;
      if (event.categoryId == null) {
        newState = currentState.copyWith(
          categoryId: null,
          selectedCategoryId: null,
          isLoadingPlaces: true,
          activeFilters: null,
          clearSelectedCategoryId: true,
          clearCategoryId: true,
        );
      } else {
        newState = currentState.copyWith(
          categoryId: event.categoryId,
          selectedCategoryId: event.categoryId,
          isLoadingPlaces: true,
          activeFilters: null,
        );
      }

      emit(newState);
    }

    // Request places with new category - đảm bảo selectedCategoryId được preserve
    add(PlacesRequested(
      categoryId: event.categoryId,
      search: currentState is PlacesLoaded ? currentState.searchQuery : null,
    ));
  }

  Future<void> _onLocationRequested(
    LocationRequested event,
    Emitter<PlaceState> emit,
  ) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      final currentState = state;
      if (currentState is PlacesLoaded) {
        emit(PlacesLoaded(
          places: currentState.places,
          searchQuery: currentState.searchQuery,
          categoryId: currentState.categoryId,
          hasMore: currentState.hasMore,
          categories: currentState.categories,
          selectedCategoryId: currentState.selectedCategoryId,
          userLat: position.latitude,
          userLng: position.longitude,
        ));
      } else {
        emit(PlaceLocationLoaded(
          lat: position.latitude,
          lng: position.longitude,
        ));
      }
    } catch (_) {
      // Ignore location errors silently
    }
  }

  Future<void> _onSearchChanged(
    SearchChanged event,
    Emitter<PlaceState> emit,
  ) async {
    // Cancel previous search debounce timer
    _searchDebounceTimer?.cancel();

    // Update search query in current state
    final currentState = state;
    if (currentState is PlacesLoaded) {
      emit(PlacesLoaded(
        places: currentState.places,
        searchQuery: event.query,
        categoryId: currentState.categoryId,
        hasMore: currentState.hasMore,
        categories: currentState.categories,
        selectedCategoryId: currentState.selectedCategoryId,
        userLat: currentState.userLat,
        userLng: currentState.userLng,
      ));
    }

    // Set debounce timer (500ms)
    _searchDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      add(PlacesRequested(
        search: event.query.isEmpty ? null : event.query,
        categoryId:
            currentState is PlacesLoaded ? currentState.categoryId : null,
      ));
    });
  }

  Future<void> _onFilterApplied(
    FilterApplied event,
    Emitter<PlaceState> emit,
  ) async {
    final previousState = state;
    var normalizedFilters = event.filters.copyWith(
      selectedTags: Set<String>.from(event.filters.selectedTags),
    );

    if (normalizedFilters.distance != null &&
        normalizedFilters.distance! > 0 &&
        (normalizedFilters.latitude == null ||
            normalizedFilters.longitude == null)) {
      try {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        normalizedFilters = normalizedFilters.copyWith(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      } catch (e) {
        normalizedFilters = normalizedFilters.copyWith(distance: 0);
      }
    } else if (normalizedFilters.distance == 0) {
      normalizedFilters = normalizedFilters.copyWith(
        latitude: null,
        longitude: null,
      );
    }

    final isMeaningful =
        _placeFilterService.isMeaningfulFilter(normalizedFilters);
    _activeFilters = isMeaningful ? normalizedFilters : null;

    // Emit loading state ngay lập tức với activeFilters mới
    if (previousState is PlacesLoaded) {
      final loadingState = previousState.copyWith(
        isLoadingPlaces: true,
        activeFilters: _activeFilters,
        clearActiveFilters: _activeFilters == null,
      );
      emit(loadingState);
    } else {
      emit(PlaceLoading());
    }

    // Dispatch PlacesRequested để load places mới với filters
    final searchQuery =
        previousState is PlacesLoaded ? previousState.searchQuery : null;

    add(PlacesRequested(
      page: 1,
      search: searchQuery,
    ));
  }

  Future<List<Place>> _fetchPlaces({
    required int page,
    int? categoryId,
    String? search,
    FilterOptions? filters,
  }) async {
    final query = _placeFilterService.buildFilterQuery(
      filters: filters,
      fallbackCategoryId: categoryId,
    );

    final finalCategoryIds =
        query.categoryIds ?? (categoryId != null ? [categoryId] : null);

    final places = await _placeService.getPlaces(
      page: page,
      perPage: _pageSize,
      categoryId: null,
      categoryIds: finalCategoryIds,
      priceMin: query.priceMin,
      priceMax: query.priceMax,
      latitude: query.latitude,
      longitude: query.longitude,
      distanceKm: query.distanceKm,
      tags: query.tags,
      tagIds: query.tagIds,
      activityGroupIds: query.activityGroupIds,
      sortBy: query.sortBy,
      sortOrder: query.sortOrder,
      searchQuery: search,
    );

    return places;
  }
}
