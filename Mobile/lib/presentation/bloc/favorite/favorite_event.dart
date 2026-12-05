abstract class FavoriteEvent {}

class LoadFavoritesEvent extends FavoriteEvent {
  final bool refresh;
  final int page;
  final String? searchQuery;

  LoadFavoritesEvent({
    this.refresh = false,
    this.page = 1,
    this.searchQuery,
  });
}

class RemoveFavoriteEvent extends FavoriteEvent {
  final int placeId;

  RemoveFavoriteEvent(this.placeId);
}

class SearchFavoritesEvent extends FavoriteEvent {
  final String query;

  SearchFavoritesEvent(this.query);
}

class ClearSearchEvent extends FavoriteEvent {}
