import '../../../models/place.dart';

abstract class SpinState {}

class SpinInitial extends SpinState {}

class SpinLoading extends SpinState {}

class SpinLoaded extends SpinState {
  final List<Place> favoritePlaces;
  final List<Place> wheelItems;

  SpinLoaded({
    required this.favoritePlaces,
    required this.wheelItems,
  });

  SpinLoaded copyWith({
    List<Place>? favoritePlaces,
    List<Place>? wheelItems,
  }) {
    return SpinLoaded(
      favoritePlaces: favoritePlaces ?? this.favoritePlaces,
      wheelItems: wheelItems ?? this.wheelItems,
    );
  }
}

class SpinError extends SpinState {
  final String message;

  SpinError(this.message);
}
