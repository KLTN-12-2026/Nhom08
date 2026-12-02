import '../../../models/place.dart';

abstract class SpinEvent {}

class LoadFavoritePlacesEvent extends SpinEvent {
  final bool refresh;

  LoadFavoritePlacesEvent({this.refresh = false});
}

class AddPlaceToWheelEvent extends SpinEvent {
  final Place place;

  AddPlaceToWheelEvent(this.place);
}

class RemovePlaceFromWheelEvent extends SpinEvent {
  final Place place;

  RemovePlaceFromWheelEvent(this.place);
}

class ClearWheelEvent extends SpinEvent {}

class AddAllPlacesToWheelEvent extends SpinEvent {}
