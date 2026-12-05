part of 'place_edit_bloc.dart';

sealed class PlaceEditState extends Equatable {
  const PlaceEditState();
  @override
  List<Object?> get props => [];
}

class PlaceEditLoading extends PlaceEditState {
  const PlaceEditLoading();
}

class PlaceEditReady extends PlaceEditState {
  // Activity groups instead of categories
  final List<ActivityGroup> activityGroups;
  final int? selectedActivityGroupId;
  final bool isLoadingActivityGroups;
  final String? activityGroupError;

  final List<File?> selectedImages;
  final List<int> existingImageIds;
  final List<String> existingImageUrls;
  final bool imagesLoading;

  // Place data fields
  final String name;
  final String description;
  final String address;
  final double rating;
  final bool isInitialLoad;

  const PlaceEditReady({
    this.activityGroups = const [],
    this.selectedActivityGroupId,
    this.isLoadingActivityGroups = false,
    this.activityGroupError,
    required this.selectedImages,
    this.existingImageIds = const [],
    this.existingImageUrls = const [],
    this.imagesLoading = false,
    this.name = '',
    this.description = '',
    this.address = '',
    this.rating = 0.0,
    this.isInitialLoad = false,
  });

  PlaceEditReady copyWith({
    List<ActivityGroup>? activityGroups,
    int? selectedActivityGroupId,
    bool? clearSelectedActivityGroupId,
    bool? isLoadingActivityGroups,
    String? activityGroupError,
    bool? clearActivityGroupError,
    List<File?>? selectedImages,
    List<int>? existingImageIds,
    List<String>? existingImageUrls,
    bool? imagesLoading,
    String? name,
    String? description,
    String? address,
    double? rating,
    bool? isInitialLoad,
  }) {
    return PlaceEditReady(
      activityGroups: activityGroups ?? this.activityGroups,
      selectedActivityGroupId: clearSelectedActivityGroupId == true
          ? null
          : (selectedActivityGroupId ?? this.selectedActivityGroupId),
      isLoadingActivityGroups:
          isLoadingActivityGroups ?? this.isLoadingActivityGroups,
      activityGroupError: clearActivityGroupError == true
          ? null
          : (activityGroupError ?? this.activityGroupError),
      selectedImages: selectedImages ?? this.selectedImages,
      existingImageIds: existingImageIds ?? this.existingImageIds,
      existingImageUrls: existingImageUrls ?? this.existingImageUrls,
      imagesLoading: imagesLoading ?? this.imagesLoading,
      name: name ?? this.name,
      description: description ?? this.description,
      address: address ?? this.address,
      rating: rating ?? this.rating,
      isInitialLoad: isInitialLoad ?? this.isInitialLoad,
    );
  }

  @override
  List<Object?> get props => [
        activityGroups,
        selectedActivityGroupId,
        isLoadingActivityGroups,
        activityGroupError,
        selectedImages,
        existingImageIds,
        existingImageUrls,
        imagesLoading,
        name,
        description,
        address,
        rating,
        isInitialLoad,
      ];
}

class PlaceEditSubmitting extends PlaceEditState {
  final List<File?> selectedImages;
  final List<int> existingImageIds;
  final List<String> existingImageUrls;
  final bool imagesLoading;
  final double rating;

  const PlaceEditSubmitting({
    required this.selectedImages,
    this.existingImageIds = const [],
    this.existingImageUrls = const [],
    this.imagesLoading = false,
    this.rating = 0.0,
  });

  factory PlaceEditSubmitting.from(PlaceEditReady ready) {
    return PlaceEditSubmitting(
      selectedImages: ready.selectedImages,
      existingImageIds: ready.existingImageIds,
      existingImageUrls: ready.existingImageUrls,
      imagesLoading: ready.imagesLoading,
      rating: ready.rating,
    );
  }
}

class PlaceEditSuccess extends PlaceEditState {}

class PlaceEditError extends PlaceEditState {
  final String message;
  const PlaceEditError(this.message);

  @override
  List<Object?> get props => [message];
}
