part of 'place_form_bloc.dart';

sealed class PlaceFormEvent extends Equatable {
  const PlaceFormEvent();

  @override
  List<Object?> get props => [];
}

class CategoriesLoaded extends PlaceFormEvent {}

class CategoryCreated extends PlaceFormEvent {
  final String name;
  final String displayName;
  final String? description;

  const CategoryCreated({
    required this.name,
    required this.displayName,
    this.description,
  });

  @override
  List<Object?> get props => [name, displayName, description];
}

class CategorySelected extends PlaceFormEvent {
  final String? category;

  const CategorySelected(this.category);

  @override
  List<Object?> get props => [category];
}

class ImageSelected extends PlaceFormEvent {
  final int index;
  final File? imageFile;

  const ImageSelected({
    required this.index,
    required this.imageFile,
  });

  @override
  List<Object?> get props => [index, imageFile];
}

class ImageRemoved extends PlaceFormEvent {
  final int index;

  const ImageRemoved(this.index);

  @override
  List<Object?> get props => [index];
}

class ImageFieldAdded extends PlaceFormEvent {}

class PlaceSubmitted extends PlaceFormEvent {
  final String name;
  final String description;
  final String address;
  final List<String> categories;
  final double? rating;
  final List<File> images;
  final double? latitude;
  final double? longitude;
  final int? averagePrice;

  const PlaceSubmitted({
    required this.name,
    required this.description,
    required this.address,
    required this.categories,
    this.rating,
    required this.images,
    this.latitude,
    this.longitude,
    this.averagePrice,
  });

  @override
  List<Object?> get props => [
        name,
        description,
        address,
        categories,
        rating,
        images,
        latitude,
        longitude,
        averagePrice,
      ];
}

class PlaceDeleted extends PlaceFormEvent {
  final int placeId;
  final bool force;
  final String? reason;

  const PlaceDeleted({
    required this.placeId,
    this.force = false,
    this.reason,
  });

  @override
  List<Object?> get props => [placeId, force, reason];
}

class NameChanged extends PlaceFormEvent {
  final String name;
  const NameChanged(this.name);
  @override
  List<Object?> get props => [name];
}

class AddressChanged extends PlaceFormEvent {
  final String address;
  const AddressChanged(this.address);
  @override
  List<Object?> get props => [address];
}

class PriceChanged extends PlaceFormEvent {
  final String price;
  const PriceChanged(this.price);
  @override
  List<Object?> get props => [price];
}

class DescriptionChanged extends PlaceFormEvent {
  final String description;
  const DescriptionChanged(this.description);
  @override
  List<Object?> get props => [description];
}

class DescriptionFocusChanged extends PlaceFormEvent {
  final bool isFocused;
  const DescriptionFocusChanged(this.isFocused);
  @override
  List<Object?> get props => [isFocused];
}

class RatingChanged extends PlaceFormEvent {
  final double rating;
  const RatingChanged(this.rating);
  @override
  List<Object?> get props => [rating];
}

class LocationChanged extends PlaceFormEvent {
  final double? latitude;
  final double? longitude;
  final String? address;
  const LocationChanged({
    this.latitude,
    this.longitude,
    this.address,
  });
  @override
  List<Object?> get props => [latitude, longitude, address];
}

// Activity Group Events
class ActivityGroupsLoaded extends PlaceFormEvent {
  const ActivityGroupsLoaded();
}

class ActivityGroupSelected extends PlaceFormEvent {
  final int? groupId;
  const ActivityGroupSelected(this.groupId);
  @override
  List<Object?> get props => [groupId];
}
