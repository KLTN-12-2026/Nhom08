import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:trove/data/response/plan/activity_groups_response.dart';
import 'package:trove/services/activity_service.dart';
import 'package:trove/services/place_service.dart';
import 'package:trove/services/cloudinary_service.dart';
import 'package:trove/data/request/place.dart';
import 'package:trove/core/utils/error_message_helper.dart';

part 'place_edit_event.dart';
part 'place_edit_state.dart';

class PlaceEditBloc extends Bloc<PlaceEditEvent, PlaceEditState> {
  final PlaceService _placeService;
  final CategoryService _categoryService;
  final ImagePicker _imagePicker;

  PlaceEditBloc({
    required PlaceService placeService,
    required CategoryService categoryService,
  })  : _placeService = placeService,
        _categoryService = categoryService,
        _imagePicker = ImagePicker(),
        super(const PlaceEditLoading()) {
    on<PlaceEditStarted>(_onStarted);
    on<PlaceEditActivityGroupsLoaded>(_onActivityGroupsLoaded);
    on<PlaceEditActivityGroupSelected>(_onActivityGroupSelected);
    on<PlaceEditRatingChanged>(_onRatingChanged);
    on<PlaceEditImageFieldAdded>(_onImageFieldAdded);
    on<PlaceEditImageSelected>(_onImageSelected);
    on<PlaceEditSubmitted>(_onSubmitted);
    on<PlaceEditExistingImagesRequested>(_onExistingImagesRequested);
    on<PlaceEditExistingImageRemovedLocally>(_onExistingImageRemovedLocally);
    on<PlaceEditExistingImageDeleted>(_onExistingImageDeleted);
  }

  Future<void> _onStarted(
    PlaceEditStarted event,
    Emitter<PlaceEditState> emit,
  ) async {
    emit(const PlaceEditLoading());
    try {
      // Fetch latest place detail
      final detailData =
          await _placeService.getPlaceById(event.placeId.toString());
      final place = detailData?.toDomain();

      if (place == null) {
        emit(const PlaceEditError('Không tìm thấy thông tin địa điểm'));
        return;
      }

      // Get activity group ID from place (if available)
      int? selectedActivityGroupId = place.activityGroups?.isNotEmpty == true
          ? place.activityGroups!.first.id
          : null;

      emit(PlaceEditReady(
        selectedImages: const [],
        existingImageIds: place.images.map((e) => e.id).toList(),
        existingImageUrls:
            place.images.map((item) => item.getAbsoluteUrl()).toList(),
        name: place.name,
        description: place.description,
        address: place.address,
        rating: place.rating,
        imagesLoading: false,
        isInitialLoad: true,
        selectedActivityGroupId: selectedActivityGroupId,
        activityGroups: const [], // Will be loaded separately
      ));
    } catch (e) {
      emit(PlaceEditError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }

  // Activity group event handlers
  Future<void> _onActivityGroupsLoaded(
    PlaceEditActivityGroupsLoaded event,
    Emitter<PlaceEditState> emit,
  ) async {
    final current = state;
    if (current is PlaceEditReady) {
      emit(current.copyWith(
        isLoadingActivityGroups: true,
        clearActivityGroupError: true,
      ));

      try {
        final groups = await _categoryService.getActivityGroups();
        emit(current.copyWith(
          activityGroups: groups,
          isLoadingActivityGroups: false,
        ));
      } catch (e) {
        emit(current.copyWith(
          isLoadingActivityGroups: false,
          activityGroupError: ErrorMessageHelper.getFriendlyMessage(e),
        ));
      }
    }
  }

  void _onActivityGroupSelected(
    PlaceEditActivityGroupSelected event,
    Emitter<PlaceEditState> emit,
  ) {
    final current = state;
    if (current is PlaceEditReady) {
      // Toggle: if same group is selected, deselect it
      if (current.selectedActivityGroupId == event.groupId) {
        emit(current.copyWith(clearSelectedActivityGroupId: true));
      } else {
        emit(current.copyWith(selectedActivityGroupId: event.groupId));
      }
    }
  }

  void _onRatingChanged(
    PlaceEditRatingChanged event,
    Emitter<PlaceEditState> emit,
  ) {
    final current = state;
    if (current is PlaceEditReady) {
      emit(current.copyWith(rating: event.rating));
    }
  }

  void _onImageFieldAdded(
    PlaceEditImageFieldAdded event,
    Emitter<PlaceEditState> emit,
  ) {
    final current = state;
    if (current is PlaceEditReady) {
      final images = List<File?>.from(current.selectedImages);
      images.add(null);
      emit(current.copyWith(selectedImages: images));
    }
  }

  void _onImageSelected(
    PlaceEditImageSelected event,
    Emitter<PlaceEditState> emit,
  ) {
    final current = state;
    if (current is PlaceEditReady) {
      final images = List<File?>.from(current.selectedImages);
      if (event.index < images.length) {
        images[event.index] = event.imageFile;
      } else {
        // expand list to index
        while (images.length <= event.index) {
          images.add(null);
        }
        images[event.index] = event.imageFile;
      }

      if (event.imageFile != null &&
          images.where((f) => f != null).length < 10 &&
          images.last != null) {
        images.add(null);
      }

      emit(current.copyWith(selectedImages: images));
    }
  }

  Future<void> pickImage(ImageSource source, int index) async {
    try {
      final XFile? picked = await _imagePicker.pickImage(source: source);
      if (picked != null) {
        add(PlaceEditImageSelected(index: index, imageFile: File(picked.path)));
      }
    } catch (_) {
      add(PlaceEditImageSelected(index: index, imageFile: null));
    }
  }

  Future<void> _onSubmitted(
    PlaceEditSubmitted event,
    Emitter<PlaceEditState> emit,
  ) async {
    final current = state;
    if (current is! PlaceEditReady) return;

    emit(PlaceEditSubmitting.from(current));
    try {
      // ✅ NEW: Upload new images to Cloudinary first
      final List<String> allImageUrls = [];

      // 1. Add existing image URLs (keep)
      allImageUrls.addAll(current.existingImageUrls);

      // 2. Upload new images to Cloudinary and add URLs
      final newImages =
          current.selectedImages.where((f) => f != null).cast<File>().toList();

      if (newImages.isNotEmpty) {
        print('📤 Uploading ${newImages.length} new images to Cloudinary...');
        final cloudinaryService = CloudinaryService();

        for (final image in newImages) {
          final url =
              await cloudinaryService.uploadImage(image, folder: 'places');
          if (url != null) {
            allImageUrls.add(url);
            print('✅ Uploaded: $url');
          } else {
            print('❌ Failed to upload image: ${image.path}');
          }
        }
      }

      final request = UpdatePlaceRequest(
        name: event.name,
        description:
            event.description?.isNotEmpty == true ? event.description : null,
        address: event.address,
        activityGroupId: event.activityGroupId, // Use activity group ID
        rating: event.rating,
        imageUrls:
            allImageUrls.isNotEmpty ? allImageUrls : null, // ✅ Send all URLs
      );

      print('📝 Updating place with ${allImageUrls.length} image URLs');
      print('   Activity Group ID: ${event.activityGroupId}');
      print('   Existing: ${current.existingImageUrls.length}');
      print('   New: ${newImages.length}');

      await _placeService.updatePlace(
        placeId: event.placeId,
        request: request,
        images: null, // ✅ Don't send files, only URLs
      );

      emit(PlaceEditSuccess());
    } catch (e) {
      print('❌ PlaceEdit error: $e');
      emit(PlaceEditError(ErrorMessageHelper.getFriendlyMessage(e)));
      emit(current); // return to ready state for further edits
    }
  }

  Future<void> _onExistingImagesRequested(
    PlaceEditExistingImagesRequested event,
    Emitter<PlaceEditState> emit,
  ) async {
    final current = state;
    if (current is! PlaceEditReady) return;
    try {
      emit(current.copyWith(imagesLoading: false));
    } catch (_) {}
  }

  /// Remove existing image from UI only (no API call)
  /// Image will be excluded from imageUrls on submit
  Future<void> _onExistingImageRemovedLocally(
    PlaceEditExistingImageRemovedLocally event,
    Emitter<PlaceEditState> emit,
  ) async {
    final current = state;
    if (current is! PlaceEditReady) return;

    if (event.index < 0 || event.index >= current.existingImageUrls.length) {
      return; // Invalid index
    }

    final newIds = List<int>.from(current.existingImageIds)
      ..removeAt(event.index);
    final newUrls = List<String>.from(current.existingImageUrls)
      ..removeAt(event.index);

    emit(current.copyWith(
      existingImageIds: newIds,
      existingImageUrls: newUrls,
    ));
  }

  Future<void> _onExistingImageDeleted(
    PlaceEditExistingImageDeleted event,
    Emitter<PlaceEditState> emit,
  ) async {
    final current = state;
    if (current is! PlaceEditReady) return;
    try {
      await _placeService.deletePlaceImage(
        placeId: event.placeId,
        imageId: event.imageId,
      );
      final idx = current.existingImageIds.indexOf(event.imageId);
      if (idx != -1) {
        final newIds = List<int>.from(current.existingImageIds)..removeAt(idx);
        final newUrls = List<String>.from(current.existingImageUrls)
          ..removeAt(idx);
        emit(current.copyWith(
            existingImageIds: newIds, existingImageUrls: newUrls));
      }
    } catch (e) {
      emit(PlaceEditError(ErrorMessageHelper.getFriendlyMessage(e)));
      emit(current);
    }
  }
}
