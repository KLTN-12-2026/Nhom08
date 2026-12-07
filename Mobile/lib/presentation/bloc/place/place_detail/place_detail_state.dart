// lib/presentation/bloc/place/place_detail_state.dart
part of 'place_detail_bloc.dart';

sealed class PlaceDetailState extends Equatable {
  const PlaceDetailState();

  @override
  List<Object?> get props => [];
}

class PlaceDetailInitial extends PlaceDetailState {}

class PlaceDetailLoading extends PlaceDetailState {}

class PlaceDetailLoaded extends PlaceDetailState {
  final PlaceDetailData place;
  const PlaceDetailLoaded({required this.place});

  @override
  List<Object?> get props => [place];
}

class PlaceDetailTogglingFavorite extends PlaceDetailState {
  final PlaceDetailData place;
  const PlaceDetailTogglingFavorite({required this.place});

  @override
  List<Object?> get props => [place];
}

class PlaceDetailFavoriteToggleSuccess extends PlaceDetailState {
  final bool isFavorited;
  final String message;
  const PlaceDetailFavoriteToggleSuccess({
    required this.isFavorited,
    required this.message,
  });

  @override
  List<Object?> get props => [isFavorited, message];
}

class PlaceDetailError extends PlaceDetailState {
  final String message;
  const PlaceDetailError({required this.message});

  @override
  List<Object?> get props => [message];
}
