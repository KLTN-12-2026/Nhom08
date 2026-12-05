part of 'place_edit_bloc.dart';

sealed class PlaceEditEvent extends Equatable {
  const PlaceEditEvent();
  @override
  List<Object?> get props => [];
}

class PlaceEditStarted extends PlaceEditEvent {
  final int placeId;
  const PlaceEditStarted({required this.placeId});

  @override
  List<Object?> get props => [placeId];
}

// Activity group events
class PlaceEditActivityGroupsLoaded extends PlaceEditEvent {
  const PlaceEditActivityGroupsLoaded();
}

class PlaceEditActivityGroupSelected extends PlaceEditEvent {
  final int groupId;
  const PlaceEditActivityGroupSelected(this.groupId);

  @override
  List<Object?> get props => [groupId];
}

class PlaceEditRatingChanged extends PlaceEditEvent {
  final double rating;
  const PlaceEditRatingChanged(this.rating);

  @override
  List<Object?> get props => [rating];
}

class PlaceEditImageFieldAdded extends PlaceEditEvent {}

class PlaceEditImageSelected extends PlaceEditEvent {
  final int index;
  final File? imageFile;
  const PlaceEditImageSelected({required this.index, required this.imageFile});

  @override
  List<Object?> get props => [index, imageFile];
}

class PlaceEditExistingImagesRequested extends PlaceEditEvent {
  final int placeId;
  const PlaceEditExistingImagesRequested(this.placeId);
  @override
  List<Object?> get props => [placeId];
}

/// Remove image from UI only (no API call)
/// Actual deletion happens on submit
class PlaceEditExistingImageRemovedLocally extends PlaceEditEvent {
  final int index;
  const PlaceEditExistingImageRemovedLocally({required this.index});
  @override
  List<Object?> get props => [index];
}

class PlaceEditExistingImageDeleted extends PlaceEditEvent {
  final int placeId;
  final int imageId;
  const PlaceEditExistingImageDeleted(
      {required this.placeId, required this.imageId});
  @override
  List<Object?> get props => [placeId, imageId];
}

class PlaceEditSubmitted extends PlaceEditEvent {
  final int placeId;
  final String name;
  final String address;
  final String? description;
  final int? activityGroupId; // Changed from categoryKey
  final double rating;

  const PlaceEditSubmitted({
    required this.placeId,
    required this.name,
    required this.address,
    required this.description,
    this.activityGroupId, // Optional now
    required this.rating,
  });

  @override
  List<Object?> get props => [
        placeId,
        name,
        address,
        description,
        activityGroupId,
        rating,
      ];
}
