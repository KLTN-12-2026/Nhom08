import '../../../data/response/place/favorite_place_list_response.dart';

abstract class FavoriteState {}

class FavoriteInitial extends FavoriteState {}

class FavoriteLoading extends FavoriteState {}

class FavoriteLoaded extends FavoriteState {
  final List<FavoritePlaceItem> favorites;
  final int total;
  final int currentPage;
  final bool hasMoreData;
  final String? searchQuery;
  final bool isSearching;

  FavoriteLoaded({
    required this.favorites,
    required this.total,
    required this.currentPage,
    required this.hasMoreData,
    this.searchQuery,
    this.isSearching = false,
  });

  FavoriteLoaded copyWith({
    List<FavoritePlaceItem>? favorites,
    int? total,
    int? currentPage,
    bool? hasMoreData,
    String? searchQuery,
    bool? isSearching,
  }) {
    return FavoriteLoaded(
      favorites: favorites ?? this.favorites,
      total: total ?? this.total,
      currentPage: currentPage ?? this.currentPage,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearching: isSearching ?? this.isSearching,
    );
  }
}

class FavoriteError extends FavoriteState {
  final String message;

  FavoriteError(this.message);
}

class FavoriteRemoving extends FavoriteState {
  final int placeId;

  FavoriteRemoving(this.placeId);
}

class FavoriteRemoved extends FavoriteState {
  final int placeId;
  final String message;

  FavoriteRemoved(this.placeId, this.message);
}

class FavoriteRemoveError extends FavoriteState {
  final String message;

  FavoriteRemoveError(this.message);
}
