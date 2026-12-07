import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:trove/data/request/place.dart';
import 'dart:io';
import 'package:trove/models/category.dart';
import 'package:trove/services/place_service.dart';
import 'package:trove/services/activity_service.dart';
import 'package:trove/services/cloudinary_service.dart';
import 'package:trove/data/response/plan/activity_groups_response.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:trove/core/utils/error_message_helper.dart';

part 'place_form_event.dart';
part 'place_form_state.dart';

class PlaceFormBloc extends Bloc<PlaceFormEvent, PlaceFormState> {
  final PlaceService _placeService;
  final CategoryService _categoryService;
  final CloudinaryService _cloudinaryService;
  final ImagePicker _imagePicker;

  PlaceFormBloc({
    required PlaceService placeService,
    required CategoryService categoryService,
    required CloudinaryService cloudinaryService,
  })  : _placeService = placeService,
        _categoryService = categoryService,
        _cloudinaryService = cloudinaryService,
        _imagePicker = ImagePicker(),
        super(PlaceFormInitial()) {
    on<CategoriesLoaded>(_onCategoriesLoaded);
    on<CategoryCreated>(_onCategoryCreated);
    on<CategorySelected>(_onCategorySelected);
    on<ImageSelected>(_onImageSelected);
    on<ImageRemoved>(_onImageRemoved);
    on<ImageFieldAdded>(_onImageFieldAdded);
    on<PlaceSubmitted>(_onPlaceSubmitted);
    on<PlaceDeleted>(_onPlaceDeleted);
    on<NameChanged>(_onNameChanged);
    on<AddressChanged>(_onAddressChanged);
    on<PriceChanged>(_onPriceChanged);
    on<DescriptionChanged>(_onDescriptionChanged);
    on<DescriptionFocusChanged>(_onDescriptionFocusChanged);
    on<RatingChanged>(_onRatingChanged);
    on<LocationChanged>(_onLocationChanged);
    on<ActivityGroupsLoaded>(_onActivityGroupsLoaded);
    on<ActivityGroupSelected>(_onActivityGroupSelected);
  }

  void _emitErrorWithCurrentState(
    Emitter<PlaceFormState> emit,
    String message, {
    PlaceFormCategoriesLoaded? fallbackState,
  }) {
    emit(PlaceFormError(message));

    if (fallbackState != null) {
      emit(
        fallbackState.copyWith(
          categories: List<Category>.from(fallbackState.categories),
          selectedCategories:
              List<String>.from(fallbackState.selectedCategories),
          selectedImages: List<File?>.from(fallbackState.selectedImages),
        ),
      );
    }
  }

  Future<void> _onCategoriesLoaded(
    CategoriesLoaded event,
    Emitter<PlaceFormState> emit,
  ) async {
    emit(PlaceFormLoading());
    try {
      final categories = await _categoryService.getCategories();
      emit(PlaceFormCategoriesLoaded(categories));
    } catch (e) {
      emit(PlaceFormError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }

  void _onCategorySelected(
    CategorySelected event,
    Emitter<PlaceFormState> emit,
  ) {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      final currentSelected =
          List<String>.from(currentState.selectedCategories);

      if (event.category != null) {
        // Toggle category: nếu đã chọn thì bỏ, chưa chọn thì thêm
        if (currentSelected.contains(event.category!)) {
          currentSelected.remove(event.category!);
        } else {
          currentSelected.add(event.category!);
        }
      }

      emit(currentState.copyWith(selectedCategories: currentSelected));
    }
  }

  Future<void> _onCategoryCreated(
    CategoryCreated event,
    Emitter<PlaceFormState> emit,
  ) async {
    try {
      await _categoryService.createCategory(
        name: event.name,
        displayName: event.displayName,
        description: event.description,
        isActive: true,
      );

      // Reload categories
      final categories = await _categoryService.getCategories();
      emit(PlaceFormCategoriesLoaded(categories,
          selectedCategories: [event.name]));
    } catch (e) {
      final fallbackState = state is PlaceFormCategoriesLoaded
          ? state as PlaceFormCategoriesLoaded
          : null;
      _emitErrorWithCurrentState(
        emit,
        e.toString(),
        fallbackState: fallbackState,
      );
    }
  }

  void _onImageSelected(
    ImageSelected event,
    Emitter<PlaceFormState> emit,
  ) {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      final newImages = List<File?>.from(currentState.selectedImages);

      if (event.index < newImages.length) {
        newImages[event.index] = event.imageFile;

        // Tự động thêm slot mới nếu slot hiện tại có ảnh và chưa đủ 10 ảnh
        if (event.imageFile != null &&
            event.index == newImages.length - 1 &&
            newImages.where((file) => file != null).length < 10) {
          newImages.add(null); // Thêm slot trống mới
        }

        emit(currentState.copyWith(selectedImages: newImages));
      }
    }
  }

  void _onImageRemoved(
    ImageRemoved event,
    Emitter<PlaceFormState> emit,
  ) {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      final newImages = List<File?>.from(currentState.selectedImages);

      if (event.index < newImages.length) {
        newImages.removeAt(event.index);
        if (newImages.isEmpty) {
          newImages.add(null); // Luôn có ít nhất 1 slot
        }
        emit(currentState.copyWith(selectedImages: newImages));
      }
    }
  }

  void _onImageFieldAdded(
    ImageFieldAdded event,
    Emitter<PlaceFormState> emit,
  ) {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      final newImages = List<File?>.from(currentState.selectedImages);
      newImages.add(null);
      emit(currentState.copyWith(selectedImages: newImages));
    }
  }

// ... existing code ...

  Future<void> _onPlaceSubmitted(
    PlaceSubmitted event,
    Emitter<PlaceFormState> emit,
  ) async {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      // Set isSubmitting to true to show loading on button only
      emit(currentState.copyWith(isSubmitting: true));

      try {
        // Validate categories
        if (event.categories.isEmpty) {
          emit(currentState.copyWith(isSubmitting: false));
          emit(PlaceFormError('Vui lòng chọn ít nhất một danh mục'));
          emit(currentState);
          return;
        }

        // Tìm category ID từ tên category (lấy category đầu tiên)
        final selectedCategory = currentState.categories.firstWhere(
          (cat) => cat.name == event.categories.first,
          orElse: () => throw Exception('Category không tồn tại'),
        );

        print("🔍 PlaceFormBloc: Selected category ID: ${selectedCategory.id}");

        // Validation trước khi tạo request
        if (event.name.trim().isEmpty) {
          emit(currentState.copyWith(isSubmitting: false));
          emit(PlaceFormError('Tên địa điểm không được rỗng'));
          emit(currentState);
          return;
        }
        if (event.name.trim().length < 3) {
          emit(currentState.copyWith(isSubmitting: false));
          emit(PlaceFormError('Tên địa điểm phải có ít nhất 3 ký tự'));
          emit(currentState);
          return;
        }
        if (event.address.trim().isEmpty) {
          emit(currentState.copyWith(isSubmitting: false));
          emit(PlaceFormError('Địa chỉ không được rỗng'));
          emit(currentState);
          return;
        }
        if (event.address.trim().length < 5) {
          emit(currentState.copyWith(isSubmitting: false));
          emit(PlaceFormError('Địa chỉ phải có ít nhất 5 ký tự'));
          emit(currentState);
          return;
        }
        if (event.categories.isEmpty) {
          emit(currentState.copyWith(isSubmitting: false));
          emit(PlaceFormError('Vui lòng chọn ít nhất một danh mục'));
          emit(currentState);
          return;
        }
        if (event.rating == null || event.rating! < 0 || event.rating! > 5) {
          emit(currentState.copyWith(isSubmitting: false));
          emit(PlaceFormError('Đánh giá phải từ 0.0 đến 5.0'));
          emit(currentState);
          return;
        }
        if (event.description.trim().isNotEmpty &&
            event.description.trim().length < 10) {
          emit(currentState.copyWith(isSubmitting: false));
          emit(PlaceFormError('Mô tả phải có ít nhất 10 ký tự nếu có'));
          emit(currentState);
          return;
        }

        // Map all selected category names to IDs
        final selectedIds = <int>[];
        for (final catName in event.categories) {
          final match = currentState.categories.firstWhere(
            (c) => c.name == catName,
            orElse: () => throw Exception('Category không tồn tại: $catName'),
          );
          selectedIds.add(match.id);
        }

        // Images đã được filter trong UI
        final images = event.images;
        print("🔍 PlaceFormBloc: Valid images count: ${images.length}");

        // ⚡ NEW: Upload images to Cloudinary first (parallel, fast!)
        List<String>? imageUrls;
        if (images.isNotEmpty && _cloudinaryService.isConfigured()) {
          print("☁️ Uploading ${images.length} images to Cloudinary...");

          // ⏱️ Start timing the upload
          final stopwatch = Stopwatch()..start();

          imageUrls = await _cloudinaryService.uploadMultiple(
            images,
            onProgress: (completed, total) {
              print("📤 Upload progress: $completed/$total");
            },
          );

          // ⏱️ Stop timing and log duration
          stopwatch.stop();
          final uploadTimeMs = stopwatch.elapsedMilliseconds;
          final uploadTimeSec = (uploadTimeMs / 1000).toStringAsFixed(2);

          print("✅ Cloudinary upload complete! URLs: ${imageUrls.length}");
          print("⏱️ Upload time: ${uploadTimeSec}s (${uploadTimeMs}ms)");
          print(
              "📊 Average time per image: ${(uploadTimeMs / images.length).toStringAsFixed(0)}ms");
        }

        // Build request with image URLs (if available) instead of files
        final req = CreatePlaceRequest(
          name: event.name.trim(),
          address: event.address.trim(),
          description: event.description.trim().isNotEmpty
              ? event.description.trim()
              : null,
          latitude: event.latitude,
          longitude: event.longitude,
          averagePrice: event.averagePrice,
          rating: event.rating,
          categoryIds: selectedIds,
          isAnonymous: false,
          tags: const [],
          imageUrls: imageUrls, // ⚡ Send URLs instead of files
        );

        // Call backend API - much faster now since we're only sending URLs!
        // If Cloudinary is not configured, fall back to file uploads
        final response = await _placeService.createPlaceV2(
          request: req,
          images: imageUrls != null && imageUrls.isNotEmpty
              ? []
              : images, // Only send files if no URLs
        );

        if (response.success == true) {
          emit(PlaceFormSuccess());
        } else {
          emit(currentState.copyWith(isSubmitting: false));
          emit(PlaceFormError(response.message ?? 'Đăng địa điểm thất bại'));
          emit(currentState);
        }
      } catch (e) {
        print("❌ PlaceFormBloc: Error: $e");
        emit(currentState.copyWith(isSubmitting: false));
        emit(PlaceFormError('${e.toString()}'));
        emit(currentState);
      }
    }
  }

// ... existing code ...
  Future<void> pickImage(ImageSource source, int index) async {
    try {
      if (source == ImageSource.camera) {
        // Camera: vẫn chọn 1 ảnh như cũ
        final XFile? pickedFile = await _imagePicker.pickImage(
          source: source,
          imageQuality: 80, // reduce size to avoid iOS picker lag
          maxWidth: 1600, // constrain decode dimensions
          maxHeight: 1600,
        );

        if (pickedFile != null) {
          final persisted = await _persistPickedFile(pickedFile);
          add(ImageSelected(index: index, imageFile: persisted));
        }
      } else {
        // Gallery: cho phép chọn nhiều ảnh một lần
        final List<XFile> pickedFiles = await _imagePicker.pickMultiImage(
          imageQuality: 80,
          maxWidth: 1600,
          maxHeight: 1600,
        );

        if (pickedFiles.isEmpty) return;

        // Đảm bảo có đủ slot ảnh từ index trở đi
        final currentState = state;
        if (currentState is PlaceFormCategoriesLoaded) {
          final currentLen = currentState.selectedImages.length;
          final neededLastIndex = index + pickedFiles.length - 1;
          if (neededLastIndex >= currentLen) {
            final toAdd = neededLastIndex - currentLen + 1;
            for (int i = 0; i < toAdd; i++) {
              add(ImageFieldAdded());
            }
          }
        }

        int currentIndex = index;
        for (final pickedFile in pickedFiles) {
          final persisted = await _persistPickedFile(pickedFile);
          add(ImageSelected(index: currentIndex, imageFile: persisted));
          currentIndex++;
          // Giới hạn tối đa 10 ảnh
          if (currentIndex >= 10) break;
        }
      }
    } catch (e) {
      add(ImageSelected(index: index, imageFile: null));
    }
  }

  Future<File> _persistPickedFile(XFile pickedFile) async {
    final baseDir = await getTemporaryDirectory();
    final imagesDir = Directory(p.join(baseDir.path, 'place_form', 'images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final originalName = p.basename(pickedFile.path);
    final filename = '$timestamp-$originalName';
    final targetFile = File(p.join(imagesDir.path, filename));

    final pickedFileAsFile = File(pickedFile.path);
    if (await pickedFileAsFile.exists()) {
      await pickedFileAsFile.copy(targetFile.path);
      return targetFile;
    }

    // Fallback to reading bytes if direct copy failed (e.g. path inaccessible on some Android variants)
    final bytes = await pickedFile.readAsBytes();
    await targetFile.writeAsBytes(bytes, flush: true);
    return targetFile;
  }

  void _onNameChanged(
    NameChanged event,
    Emitter<PlaceFormState> emit,
  ) {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      emit(currentState.copyWith(name: event.name));
    }
  }

  void _onAddressChanged(
    AddressChanged event,
    Emitter<PlaceFormState> emit,
  ) {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      emit(currentState.copyWith(address: event.address));
    }
  }

  void _onPriceChanged(
    PriceChanged event,
    Emitter<PlaceFormState> emit,
  ) {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      emit(currentState.copyWith(price: event.price));
    }
  }

  void _onDescriptionChanged(
    DescriptionChanged event,
    Emitter<PlaceFormState> emit,
  ) {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      emit(currentState.copyWith(description: event.description));
    }
  }

  void _onDescriptionFocusChanged(
    DescriptionFocusChanged event,
    Emitter<PlaceFormState> emit,
  ) {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      emit(currentState.copyWith(isDescriptionFocused: event.isFocused));
    }
  }

  void _onRatingChanged(
    RatingChanged event,
    Emitter<PlaceFormState> emit,
  ) {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      emit(currentState.copyWith(rating: event.rating));
    }
  }

  void _onLocationChanged(
    LocationChanged event,
    Emitter<PlaceFormState> emit,
  ) {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      emit(currentState.copyWith(
        latitude: event.latitude,
        longitude: event.longitude,
        address: event.address ?? currentState.address,
      ));
    }
  }

  // ✅ Delete place
  Future<void> _onPlaceDeleted(
    PlaceDeleted event,
    Emitter<PlaceFormState> emit,
  ) async {
    emit(PlaceDeleting());

    try {
      print("🔍 PlaceFormBloc: Deleting place with ID: ${event.placeId}");
      print("🔍 PlaceFormBloc: Force delete: ${event.force}");
      print("🔍 PlaceFormBloc: Reason: ${event.reason}");

      final response = await _placeService.deletePlace(event.placeId);

      if (response.success) {
        emit(PlaceDeleteSuccess(
          message: response.message,
          deletedPlaceId: response.deletedPlaceId ?? event.placeId,
        ));
      } else {
        final fallbackState = state is PlaceFormCategoriesLoaded
            ? state as PlaceFormCategoriesLoaded
            : null;
        _emitErrorWithCurrentState(
          emit,
          response.message,
          fallbackState: fallbackState,
        );
      }
    } catch (e) {
      print("❌ PlaceFormBloc: Error deleting place: $e");
      final fallbackState = state is PlaceFormCategoriesLoaded
          ? state as PlaceFormCategoriesLoaded
          : null;
      _emitErrorWithCurrentState(
        emit,
        '${e.toString()}',
        fallbackState: fallbackState,
      );
    }
  }

  // ✅ Load activity groups
  Future<void> _onActivityGroupsLoaded(
    ActivityGroupsLoaded event,
    Emitter<PlaceFormState> emit,
  ) async {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;
      emit(currentState.copyWith(
        isLoadingActivityGroups: true,
        clearActivityGroupError: true,
      ));

      try {
        final groups = await _categoryService.getActivityGroups();
        emit(currentState.copyWith(
          activityGroups: groups,
          isLoadingActivityGroups: false,
        ));
      } catch (e) {
        emit(currentState.copyWith(
          isLoadingActivityGroups: false,
          activityGroupError: ErrorMessageHelper.getFriendlyMessage(e),
        ));
      }
    }
  }

  // ✅ Select activity group
  void _onActivityGroupSelected(
    ActivityGroupSelected event,
    Emitter<PlaceFormState> emit,
  ) {
    if (state is PlaceFormCategoriesLoaded) {
      final currentState = state as PlaceFormCategoriesLoaded;

      // Toggle: if same group is selected, deselect it
      if (currentState.selectedActivityGroupId == event.groupId) {
        emit(currentState.copyWith(clearSelectedActivityGroupId: true));
      } else {
        emit(currentState.copyWith(selectedActivityGroupId: event.groupId));
      }
    }
  }
}
