import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../services/favorite_service.dart';
import '../../../models/place.dart';
import '../../../models/media_item.dart';
import 'spin_event.dart';
import 'spin_state.dart';
import 'package:trove/core/utils/error_message_helper.dart';

class SpinBloc extends Bloc<SpinEvent, SpinState> {
  final FavoriteService _favoriteService;

  SpinBloc({required FavoriteService favoriteService})
      : _favoriteService = favoriteService,
        super(SpinInitial()) {
    on<LoadFavoritePlacesEvent>(_onLoadFavoritePlaces);
    on<AddPlaceToWheelEvent>(_onAddPlaceToWheel);
    on<RemovePlaceFromWheelEvent>(_onRemovePlaceFromWheel);
    on<ClearWheelEvent>(_onClearWheel);
    on<AddAllPlacesToWheelEvent>(_onAddAllPlacesToWheel);
  }

  Future<void> _onLoadFavoritePlaces(
    LoadFavoritePlacesEvent event,
    Emitter<SpinState> emit,
  ) async {
    try {
      if (event.refresh || state is SpinInitial) {
        emit(SpinLoading());
      }

      final response = await _favoriteService.getFavoritePlaces(
        page: 1,
      );

      if (response.success && response.data != null) {
        final favoriteItems = response.data!.favorites;

        // Convert FavoritePlaceItem to Place
        final favoritePlaces = favoriteItems.map((item) {
          final placeInfo = item.place;
          DateTime createdAt;
          try {
            createdAt = DateTime.parse(placeInfo.createdAt);
          } catch (_) {
            createdAt = DateTime.now();
          }

          return Place(
            id: placeInfo.id.toString(),
            name: placeInfo.name,
            description: placeInfo.description,
            address: placeInfo.address,
            latitude: placeInfo.latitude,
            longitude: placeInfo.longitude,
            categoryId: placeInfo.categoryId,
            rating: placeInfo.rating,
            images: placeInfo.images
                .asMap()
                .entries
                .map((entry) => MediaItem(id: entry.key, url: entry.value))
                .toList(),
            createdAt: createdAt,
            createdBy: placeInfo.userId.toString(),
            isFavorited: placeInfo.isFavorited,
            price: placeInfo.averagePrice?.toDouble(),
          );
        }).toList();

        // Get current wheel items from state if exists
        final currentWheelItems =
            state is SpinLoaded ? (state as SpinLoaded).wheelItems : <Place>[];

        emit(SpinLoaded(
          favoritePlaces: favoritePlaces,
          wheelItems: currentWheelItems,
        ));
      } else {
        emit(SpinError(response.message));
      }
    } catch (e) {
      emit(SpinError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }

  void _onAddPlaceToWheel(
    AddPlaceToWheelEvent event,
    Emitter<SpinState> emit,
  ) {
    if (state is SpinLoaded) {
      final currentState = state as SpinLoaded;
      final wheelItems = List<Place>.from(currentState.wheelItems);

      // Check if place already exists in wheel
      if (!wheelItems.any((p) => p.id == event.place.id)) {
        wheelItems.add(event.place);
        emit(currentState.copyWith(wheelItems: wheelItems));
      }
    }
  }

  void _onRemovePlaceFromWheel(
    RemovePlaceFromWheelEvent event,
    Emitter<SpinState> emit,
  ) {
    if (state is SpinLoaded) {
      final currentState = state as SpinLoaded;
      final wheelItems =
          currentState.wheelItems.where((p) => p.id != event.place.id).toList();
      emit(currentState.copyWith(wheelItems: wheelItems));
    }
  }

  void _onClearWheel(
    ClearWheelEvent event,
    Emitter<SpinState> emit,
  ) {
    if (state is SpinLoaded) {
      final currentState = state as SpinLoaded;
      emit(currentState.copyWith(wheelItems: []));
    }
  }

  void _onAddAllPlacesToWheel(
    AddAllPlacesToWheelEvent event,
    Emitter<SpinState> emit,
  ) {
    if (state is SpinLoaded) {
      final currentState = state as SpinLoaded;
      final favoritePlaces = currentState.favoritePlaces;
      final currentWheelItems = List<Place>.from(currentState.wheelItems);

      // Add all favorite places that are not already in wheel
      for (final place in favoritePlaces) {
        if (!currentWheelItems.any((p) => p.id == place.id)) {
          currentWheelItems.add(place);
        }
      }

      emit(currentState.copyWith(wheelItems: currentWheelItems));
    }
  }
}
