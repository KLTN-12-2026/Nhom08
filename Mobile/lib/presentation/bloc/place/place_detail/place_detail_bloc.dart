// lib/presentation/bloc/place/place_detail_bloc.dart

import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:trove/core/utils/error_message_helper.dart';
import 'package:trove/data/response/place/places_detail_response.dart';
import 'package:trove/services/favorite_service.dart';
import 'package:trove/services/place_service.dart';

part 'place_detail_event.dart';
part 'place_detail_state.dart';

class PlaceDetailBloc extends Bloc<PlaceDetailEvent, PlaceDetailState> {
  final PlaceService _placeService;
  final FavoriteService _favoriteService;
  Timer? _debounceTimer;

  PlaceDetailBloc({
    required PlaceService placeService,
    required FavoriteService favoriteService,
  })  : _placeService = placeService,
        _favoriteService = favoriteService,
        super(PlaceDetailInitial()) {
    on<PlaceDetailRequested>(_onPlaceDetailRequested);
    on<PlaceDetailFavoriteToggled>(_onPlaceFavoriteToggled);
    on<PlaceDetailImagesUploaded>(_onPlaceImagesUploaded);
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }

  Future<void> _onPlaceDetailRequested(
    PlaceDetailRequested event,
    Emitter<PlaceDetailState> emit,
  ) async {
    emit(PlaceDetailLoading());
    try {
      final data = await _placeService.getPlaceById(event.placeId);
      if (data != null) {
        emit(PlaceDetailLoaded(place: data));
      } else {
        emit(const PlaceDetailError(message: 'Place not found'));
      }
    } catch (e) {
      emit(
        PlaceDetailError(
          message: ErrorMessageHelper.getFriendlyMessage(e),
        ),
      );
    }
  }

  Future<void> _onPlaceFavoriteToggled(
    PlaceDetailFavoriteToggled event,
    Emitter<PlaceDetailState> emit,
  ) async {
    _debounceTimer?.cancel();

    final currentState = state;
    if (currentState is PlaceDetailLoaded) {
      final updatedPlace = currentState.place.copyWith(
        isFavorited: !(currentState.place.isFavorited ?? false),
      );
      emit(PlaceDetailLoaded(place: updatedPlace));
    }

    final originalPlace =
        currentState is PlaceDetailLoaded ? currentState.place : null;

    _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
      if (isClosed) return;

      try {
        final response =
            await _favoriteService.toggleFavoritePlace(event.placeId);
        if (isClosed) return;

        final isFavorited = response.data?.isFavorited ??
            (response.data?.favoriteId != null &&
                response.data!.favoriteId > 0);

        final currentStateAfterApi = state;
        if (currentStateAfterApi is PlaceDetailLoaded) {
          final finalPlace =
              currentStateAfterApi.place.copyWith(isFavorited: isFavorited);

          emit(PlaceDetailFavoriteToggleSuccess(
            isFavorited: isFavorited,
            message:
                isFavorited ? 'Đã thêm vào yêu thích' : 'Đã xóa khỏi yêu thích',
          ));
          emit(PlaceDetailLoaded(place: finalPlace));
        }
      } catch (e) {
        if (isClosed) return;

        if (originalPlace != null) {
          emit(PlaceDetailLoaded(place: originalPlace));
        }
        emit(PlaceDetailError(
          message: ErrorMessageHelper.getFriendlyMessage(e),
        ));
      }
    });
  }

  Future<void> _onPlaceImagesUploaded(
    PlaceDetailImagesUploaded event,
    Emitter<PlaceDetailState> emit,
  ) async {
    final currentState = state;

    try {
      await _placeService.uploadImages(
        placeId: event.placeId,
        images: event.images,
      );

      add(PlaceDetailRequested(event.placeId.toString()));
    } catch (e) {
      emit(PlaceDetailError(
        message: ErrorMessageHelper.getFriendlyMessage(e),
      ));

      if (currentState is PlaceDetailLoaded) {
        add(PlaceDetailRequested(event.placeId.toString()));
      }
    }
  }
}
