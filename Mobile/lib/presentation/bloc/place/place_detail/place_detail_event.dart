// lib/presentation/bloc/place/place_detail_event.dart
part of 'place_detail_bloc.dart';

sealed class PlaceDetailEvent extends Equatable {
  const PlaceDetailEvent();

  @override
  List<Object?> get props => [];
}

class PlaceDetailRequested extends PlaceDetailEvent {
  final String placeId;

  const PlaceDetailRequested(this.placeId);

  @override
  List<Object?> get props => [placeId];
}

class PlaceDetailFavoriteToggled extends PlaceDetailEvent {
  final int placeId;

  const PlaceDetailFavoriteToggled(this.placeId);

  @override
  List<Object?> get props => [placeId];
}

class PlaceDetailImagesUploaded extends PlaceDetailEvent {
  final int placeId;
  final List<File> images;

  const PlaceDetailImagesUploaded({
    required this.placeId,
    required this.images,
  });

  @override
  List<Object?> get props => [placeId, images];
}


