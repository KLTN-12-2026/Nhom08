part of 'place_form_bloc.dart';

sealed class PlaceFormState extends Equatable {
  const PlaceFormState();

  @override
  List<Object?> get props => [];
}

class PlaceFormInitial extends PlaceFormState {}

class PlaceFormLoading extends PlaceFormState {}

class PlaceFormCategoriesLoaded extends PlaceFormState {
  final List<Category> categories;
  final List<String> selectedCategories;
  final List<File?> selectedImages;
  final String name;
  final String address;
  final String price;
  final String description;
  final bool isDescriptionFocused;
  final double rating;
  final double? latitude;
  final double? longitude;
  final bool isSubmitting;

  // Activity Groups
  final List<ActivityGroup> activityGroups;
  final int? selectedActivityGroupId;
  final bool isLoadingActivityGroups;
  final String? activityGroupError;

  const PlaceFormCategoriesLoaded(
    this.categories, {
    this.selectedCategories = const [],
    this.selectedImages = const [null],
    this.name = '',
    this.address = '',
    this.price = '',
    this.description = '',
    this.isDescriptionFocused = false,
    this.rating = 0.0,
    this.latitude,
    this.longitude,
    this.isSubmitting = false,
    this.activityGroups = const [],
    this.selectedActivityGroupId,
    this.isLoadingActivityGroups = false,
    this.activityGroupError,
  });

  PlaceFormCategoriesLoaded copyWith({
    List<Category>? categories,
    List<String>? selectedCategories,
    List<File?>? selectedImages,
    String? name,
    String? address,
    String? price,
    String? description,
    bool? isDescriptionFocused,
    double? rating,
    double? latitude,
    double? longitude,
    bool? isSubmitting,
    List<ActivityGroup>? activityGroups,
    int? selectedActivityGroupId,
    bool clearSelectedActivityGroupId = false,
    bool? isLoadingActivityGroups,
    String? activityGroupError,
    bool clearActivityGroupError = false,
  }) {
    return PlaceFormCategoriesLoaded(
      categories ?? this.categories,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      selectedImages: selectedImages ?? this.selectedImages,
      name: name ?? this.name,
      address: address ?? this.address,
      price: price ?? this.price,
      description: description ?? this.description,
      isDescriptionFocused: isDescriptionFocused ?? this.isDescriptionFocused,
      rating: rating ?? this.rating,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      activityGroups: activityGroups ?? this.activityGroups,
      selectedActivityGroupId: clearSelectedActivityGroupId
          ? null
          : (selectedActivityGroupId ?? this.selectedActivityGroupId),
      isLoadingActivityGroups:
          isLoadingActivityGroups ?? this.isLoadingActivityGroups,
      activityGroupError: clearActivityGroupError
          ? null
          : (activityGroupError ?? this.activityGroupError),
    );
  }

  @override
  List<Object?> get props => [
        categories,
        selectedCategories,
        selectedImages,
        name,
        address,
        price,
        description,
        isDescriptionFocused,
        rating,
        latitude,
        longitude,
        isSubmitting,
        activityGroups,
        selectedActivityGroupId,
        isLoadingActivityGroups,
        activityGroupError,
      ];
}

class PlaceFormSubmitting extends PlaceFormState {}

class PlaceFormSuccess extends PlaceFormState {}

class PlaceFormError extends PlaceFormState {
  final String message;
  const PlaceFormError(this.message);

  @override
  List<Object?> get props => [message];
}

class PlaceDeleting extends PlaceFormState {}

class PlaceDeleteSuccess extends PlaceFormState {
  final String message;
  final int deletedPlaceId;

  const PlaceDeleteSuccess({
    required this.message,
    required this.deletedPlaceId,
  });

  @override
  List<Object?> get props => [message, deletedPlaceId];
}
