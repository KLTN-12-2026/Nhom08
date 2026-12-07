// lib/presentation/bloc/place/place_state.dart
part of 'place_bloc.dart';

sealed class PlaceState extends Equatable {
  const PlaceState();

  @override
  List<Object?> get props => [];
}

final class PlaceInitial extends PlaceState {}

class PlaceLoading extends PlaceState {}

class PlacesLoaded extends PlaceState {
  final List<Place> places;
  final String? searchQuery;
  final int? categoryId;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isLoadingPlaces;
  final List<Category>? categories;
  final int? selectedCategoryId;
  final bool? isLoadingCategories;
  final String? categoryError;
  final double? userLat;
  final double? userLng;
  final FilterOptions? activeFilters; // ✅ Filter đang được áp dụng

  const PlacesLoaded({
    required this.places,
    this.searchQuery,
    this.categoryId,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isLoadingPlaces = false,
    this.categories,
    this.selectedCategoryId,
    this.isLoadingCategories,
    this.categoryError,
    this.userLat,
    this.userLng,
    this.activeFilters,
  });

  PlacesLoaded copyWith({
    List<Place>? places,
    String? searchQuery,
    int? categoryId,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isLoadingPlaces,
    List<Category>? categories,
    int? selectedCategoryId,
    bool? isLoadingCategories,
    String? categoryError,
    double? userLat,
    double? userLng,
    FilterOptions? activeFilters,
    bool clearSelectedCategoryId = false,
    bool clearCategoryId = false,
    bool clearActiveFilters = false,
  }) {
    return PlacesLoaded(
      places: places ?? this.places,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isLoadingPlaces: isLoadingPlaces ?? this.isLoadingPlaces,
      categories: categories ?? this.categories,
      selectedCategoryId: clearSelectedCategoryId
          ? null
          : (selectedCategoryId != null
              ? selectedCategoryId
              : this.selectedCategoryId),
      isLoadingCategories: isLoadingCategories ?? this.isLoadingCategories,
      categoryError: categoryError ?? this.categoryError,
      userLat: userLat ?? this.userLat,
      userLng: userLng ?? this.userLng,
      activeFilters:
          clearActiveFilters ? null : (activeFilters ?? this.activeFilters),
    );
  }

  @override
  List<Object?> get props => [
        places.length,
        searchQuery,
        categoryId, // ✅ Giữ nguyên null, Equatable sẽ so sánh đúng
        hasMore,
        isLoadingMore,
        isLoadingPlaces,
        (categories ?? []).length,
        selectedCategoryId, // ✅ Giữ nguyên null
        isLoadingCategories,
        categoryError,
        userLat,
        userLng,
        activeFilters, // ✅ Equatable sẽ so sánh object, không cần workaround
      ];
}

class PlaceError extends PlaceState {
  final String message;
  const PlaceError({required this.message});

  @override
  List<Object> get props => [message];
}

class PlaceLoadingCategories extends PlaceState {}

class PlaceCategoriesLoaded extends PlaceState {
  final List<Category> categories;
  const PlaceCategoriesLoaded({required this.categories});

  @override
  List<Object> get props => [categories];
}

class PlaceCategoriesError extends PlaceState {
  final String message;
  const PlaceCategoriesError({required this.message});

  @override
  List<Object> get props => [message];
}

class PlaceLocationLoaded extends PlaceState {
  final double lat;
  final double lng;
  const PlaceLocationLoaded({required this.lat, required this.lng});

  @override
  List<Object> get props => [lat, lng];
}
