// lib/presentation/bloc/place/place_event.dart
part of 'place_bloc.dart';

sealed class PlaceEvent extends Equatable {
  const PlaceEvent();

  @override
  List<Object> get props => [];
}

class PlacesRequested extends PlaceEvent {
  final int page;
  final int? categoryId;
  final String? search;

  const PlacesRequested({
    this.page = 1,
    this.categoryId,
    this.search,
  });

  @override
  List<Object> get props => [page, categoryId ?? 0, search ?? ''];
}

class PlacesRefreshed extends PlaceEvent {
  const PlacesRefreshed();
}

class PlaceSearchCleared extends PlaceEvent {
  const PlaceSearchCleared();
}

class PlacesLoadMore extends PlaceEvent {
  final int? categoryId;
  final String? search;
  const PlacesLoadMore({this.categoryId, this.search});
  @override
  List<Object> get props => [categoryId ?? 0, search ?? ''];
}

class CategoriesRequested extends PlaceEvent {
  const CategoriesRequested();
}

class CategorySelected extends PlaceEvent {
  final int? categoryId;
  const CategorySelected(this.categoryId);
  @override
  List<Object> get props => [categoryId ?? 0];
}

class LocationRequested extends PlaceEvent {
  const LocationRequested();
}

class SearchChanged extends PlaceEvent {
  final String query;
  const SearchChanged(this.query);
  @override
  List<Object> get props => [query];
}

class FilterApplied extends PlaceEvent {
  final FilterOptions filters;
  const FilterApplied(this.filters);
  @override
  List<Object> get props => [filters];
}
