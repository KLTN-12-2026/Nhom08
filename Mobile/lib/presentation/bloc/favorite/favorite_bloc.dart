import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/core/utils/error_message_helper.dart';
import '../../../services/favorite_service.dart';
import '../../../data/response/place/favorite_place_list_response.dart';
import 'favorite_event.dart';
import 'favorite_state.dart';

class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  final FavoriteService _favoriteService;

  FavoriteBloc({required FavoriteService favoriteService})
      : _favoriteService = favoriteService,
        super(FavoriteInitial()) {
    on<LoadFavoritesEvent>(_onLoadFavorites);
    on<SearchFavoritesEvent>(_onSearchFavorites);
    on<ClearSearchEvent>(_onClearSearch);
    on<RemoveFavoriteEvent>(_onRemoveFavorite);
  }

  Future<void> _onLoadFavorites(
    LoadFavoritesEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    try {
      // If refreshing, show loading state
      if (event.refresh) {
        emit(FavoriteLoading());
      } else if (state is FavoriteLoaded) {
        // If loading more, keep current state but show loading indicator
        final currentState = state as FavoriteLoaded;
        emit(currentState.copyWith(isSearching: false));
      } else {
        emit(FavoriteLoading());
      }

      final response = await _favoriteService.getFavoritePlaces(
        page: event.page,
      );

      if (response.success && response.data != null) {
        final data = response.data!;

        if (state is FavoriteLoaded && !event.refresh) {
          // Loading more data
          final currentState = state as FavoriteLoaded;
          final newFavorites =
              List<FavoritePlaceItem>.from(currentState.favorites)
                ..addAll(data.favorites);

          emit(FavoriteLoaded(
            favorites: newFavorites,
            total: data.total,
            currentPage: event.page,
            hasMoreData: newFavorites.length < data.total,
            searchQuery: event.searchQuery,
            isSearching: false,
          ));
        } else {
          // First load or refresh
          emit(FavoriteLoaded(
            favorites: data.favorites,
            total: data.total,
            currentPage: event.page,
            hasMoreData: data.favorites.length < data.total,
            searchQuery: event.searchQuery,
            isSearching: false,
          ));
        }
      } else {
        emit(FavoriteError(response.message));
      }
    } catch (e) {
      emit(FavoriteError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }

  Future<void> _onSearchFavorites(
    SearchFavoritesEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    if (event.query.trim().isEmpty) {
      add(ClearSearchEvent());
      return;
    }

    try {
      emit(FavoriteLoading());

      final response = await _favoriteService.getFavoritePlaces(
        page: 1,
      );

      if (response.success && response.data != null) {
        final allFavorites = response.data!.favorites;

        // Filter favorites based on search query
        final filteredFavorites = allFavorites.where((favorite) {
          final place = favorite.place;
          final query = event.query.toLowerCase();

          return place.name.toLowerCase().contains(query) ||
              place.address.toLowerCase().contains(query) ||
              place.category.toLowerCase().contains(query) ||
              place.description.toLowerCase().contains(query);
        }).toList();

        emit(FavoriteLoaded(
          favorites: filteredFavorites,
          total: filteredFavorites.length,
          currentPage: 1,
          hasMoreData: false, // No pagination for search
          searchQuery: event.query,
          isSearching: true,
        ));
      } else {
        emit(FavoriteError(response.message));
      }
    } catch (e) {
      emit(FavoriteError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }

  Future<void> _onClearSearch(
    ClearSearchEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    // Reload favorites without search
    add(LoadFavoritesEvent(refresh: true));
  }

  Future<void> _onRemoveFavorite(
    RemoveFavoriteEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    try {
      await _favoriteService.removeFavoritePlace(event.placeId);

      // Remove from current state if it's loaded
      if (state is FavoriteLoaded) {
        final currentState = state as FavoriteLoaded;
        final updatedFavorites = currentState.favorites
            .where((favorite) => favorite.placeId != event.placeId)
            .toList();

        emit(FavoriteRemoved(
          event.placeId,
          'Đã xóa khỏi danh sách yêu thích',
        ));

        // Update the loaded state with removed item
        emit(FavoriteLoaded(
          favorites: updatedFavorites,
          total: currentState.total - 1,
          currentPage: currentState.currentPage,
          hasMoreData: currentState.hasMoreData,
          searchQuery: currentState.searchQuery,
          isSearching: currentState.isSearching,
        ));
      }
    } catch (e) {
      emit(FavoriteRemoveError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }
}
