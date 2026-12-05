import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:trove/presentation/bloc/place/place_edit/place_edit_bloc.dart';
import 'package:trove/presentation/bloc/bloc_factory.dart';
import 'package:trove/models/place.dart';

import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/presentation/widgets/custom_app_bar.dart';

import 'package:trove/presentation/widgets/input/primary_input.dart';
import 'package:trove/presentation/widgets/button/primary_button.dart';
import 'package:trove/presentation/widgets/snackbar/app_snack.dart';
import '../place/widgets/edit/place_edit_images.dart';

class PlaceEditScreen extends StatefulWidget {
  final Place place;

  const PlaceEditScreen({
    super.key,
    required this.place,
  });

  @override
  State<PlaceEditScreen> createState() => _PlaceEditScreenState();
}

class _PlaceEditScreenState extends State<PlaceEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  double _selectedRating = 0.0;
  bool _submitting = false;
  bool _isPlaceInitialized = false;

  @override
  void initState() {
    super.initState();
  }

  void _showImageSourceDialog(BuildContext ctx, int index) {
    showModalBottomSheet(
      context: ctx,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Chọn từ thư viện'),
              onTap: () {
                Navigator.pop(sheetContext);
                ctx.read<PlaceEditBloc>().pickImage(ImageSource.gallery, index);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Chụp ảnh mới'),
              onTap: () {
                Navigator.pop(sheetContext);
                ctx.read<PlaceEditBloc>().pickImage(ImageSource.camera, index);
              },
            ),
          ],
        ),
      ),
    );
  }

  int? _getPlaceId() {
    if (widget.place.id.isEmpty) return null;
    try {
      return int.parse(widget.place.id);
    } catch (e) {
      return null;
    }
  }

  void _submit(BuildContext context, PlaceEditReady state) {
    if (!_formKey.currentState!.validate()) return;

    // Category validation removed - no longer required (matching place_create logic)

    if (_selectedRating <= 0) {
      context.error('Vui lòng chọn đánh giá');
      return;
    }

    final placeId = _getPlaceId();
    if (placeId == null) {
      context.error('Lỗi: Không có ID địa điểm');
      return;
    }

    context.read<PlaceEditBloc>().add(PlaceEditSubmitted(
          placeId: placeId,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          address: _addressController.text.trim(),
          activityGroupId:
              state.selectedActivityGroupId, // Use activity group ID
          rating: _selectedRating,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final placeId = _getPlaceId();
    if (placeId == null) {
      return const Scaffold(
          body: Center(child: Text('Lỗi: Không có ID địa điểm')));
    }

    return BlocProvider(
      create: (context) => blocFactory.createPlaceEditBloc()
        ..add(PlaceEditStarted(placeId: placeId)),
      child: BlocListener<PlaceEditBloc, PlaceEditState>(
        listener: (context, state) {
          if (state is PlaceEditReady &&
              state.isInitialLoad &&
              !_isPlaceInitialized) {
            _nameController.text = state.name;
            _descriptionController.text = state.description;
            _addressController.text = state.address;
            _selectedRating = state.rating;
            _isPlaceInitialized = true;
            // Load activity groups
            context
                .read<PlaceEditBloc>()
                .add(const PlaceEditActivityGroupsLoaded());
          }
          if (state is PlaceEditSubmitting) {
            setState(() => _submitting = true);
          } else {
            if (_submitting) setState(() => _submitting = false);
          }
          if (state is PlaceEditSuccess) {
            context.success('Cập nhật thành công');
            final placeId = _getPlaceId();
            if (placeId != null) {
              Navigator.of(context).pop(placeId);
            } else {
              Navigator.of(context).pop();
            }
          }
          if (state is PlaceEditError) {
            debugPrint('Lỗi cập nhật: ${state.message}');
            context.error('Lỗi cập nhật: ${state.message}');
          }
        },
        child: BlocBuilder<PlaceEditBloc, PlaceEditState>(
          builder: (context, state) {
            if (state is PlaceEditLoading) {
              return _buildSkeletonScreen();
            }
            if (state is! PlaceEditReady && state is! PlaceEditSubmitting) {
              return const Scaffold(
                body: Center(child: Text('Không có dữ liệu')),
              );
            }
            List<File?> selectedImages;
            if (state is PlaceEditReady) {
              selectedImages = List<File?>.from(state.selectedImages);
            } else {
              final s = state as PlaceEditSubmitting;
              selectedImages = List<File?>.from(s.selectedImages);
            }
            _selectedRating = state is PlaceEditReady
                ? state.rating
                : (state as PlaceEditSubmitting).rating;

            return Scaffold(
              appBar: CustomAppBar(
                title: 'Chỉnh sửa địa điểm',
                backgroundColor: Colors.transparent,
                foregroundColor: textColor,
              ),
              body: SafeArea(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // if (_loadErrorMessage != null) ... removed since BLoC handles error state

                        PrimaryInput(
                          controller: _nameController,
                          hintText: 'Nhập tên địa điểm',
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Vui lòng nhập tên địa điểm';
                            }
                            if (v.trim().length < 3) {
                              return 'Tên địa điểm phải có ít nhất 3 ký tự';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        PrimaryInput(
                          controller: _descriptionController,
                          hintText: 'Mô tả ngắn',
                          maxLines: 3,
                          validator: (v) {
                            if (v != null &&
                                v.trim().isNotEmpty &&
                                v.trim().length < 10) {
                              return 'Mô tả phải có ít nhất 10 ký tự nếu có';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        PrimaryInput(
                          controller: _addressController,
                          hintText: 'Nhập địa chỉ',
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Vui lòng nhập địa chỉ';
                            }
                            if (v.trim().length < 5) {
                              return 'Địa chỉ phải có ít nhất 5 ký tự';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Nhóm hoạt động',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (state is PlaceEditReady)
                          _buildActivityGroupSelection(
                            context: context,
                            state: state,
                          ),
                        const SizedBox(height: 16),
                        // Category selector removed - no longer using categories
                        // const Text(
                        //   'Danh mục',
                        //   style: TextStyle(
                        //     fontSize: 16,
                        //     fontWeight: FontWeight.w600,
                        //   ),
                        // ),
                        // const SizedBox(height: 8),
                        // _buildCategorySelector(
                        //   context,
                        //   categories: categories,
                        //   selectedCategory: selectedCategory,
                        // ),
                        // const SizedBox(height: 16),
                        const Text(
                          'Đánh giá',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: List.generate(5, (index) {
                            final isFilled = index < _selectedRating;
                            return GestureDetector(
                              onTap: () {
                                context
                                    .read<PlaceEditBloc>()
                                    .add(PlaceEditRatingChanged(index + 1.0));
                              },
                              child: Icon(
                                isFilled ? Icons.star : Icons.star_border,
                                color: isFilled ? warningColor : textSecondary,
                                size: 32,
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Hình ảnh',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if ((state is PlaceEditReady
                            ? state.imagesLoading
                            : (state as PlaceEditSubmitting).imagesLoading))
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: List.generate(4, (index) {
                              return Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              );
                            }),
                          )
                        else if ((state is PlaceEditReady
                                ? state.existingImageUrls
                                : (state as PlaceEditSubmitting)
                                    .existingImageUrls)
                            .isNotEmpty)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ExistingImagesGrid(
                                ids: state is PlaceEditReady
                                    ? state.existingImageIds
                                    : (state as PlaceEditSubmitting)
                                        .existingImageIds,
                                urls: state is PlaceEditReady
                                    ? state.existingImageUrls
                                    : (state as PlaceEditSubmitting)
                                        .existingImageUrls,
                                placeId: _getPlaceId() ?? 0,
                              ),
                              const SizedBox(height: 16),
                            ],
                          ),
                        NewImagesGrid(
                          selectedImages: selectedImages.cast(),
                          canAddMore:
                              (selectedImages.where((f) => f != null).length +
                                      (state is PlaceEditReady
                                          ? state.existingImageUrls.length
                                          : (state as PlaceEditSubmitting)
                                              .existingImageUrls
                                              .length)) <
                                  10,
                          onAddTapped: () {
                            final emptyIndex =
                                selectedImages.indexWhere((f) => f == null);
                            final targetIndex = emptyIndex != -1
                                ? emptyIndex
                                : selectedImages.length;
                            if (emptyIndex == -1) {
                              context
                                  .read<PlaceEditBloc>()
                                  .add(PlaceEditImageFieldAdded());
                            }
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              _showImageSourceDialog(context, targetIndex);
                            });
                          },
                          showSourceDialog: _showImageSourceDialog,
                        ),
                        const SizedBox(height: 16),
                        PrimaryButton(
                          onPressed: _submitting
                              ? null
                              : () {
                                  if (state is PlaceEditReady) {
                                    _submit(context, state);
                                  }
                                },
                          child: _submitting
                              ? const SizedBox(
                                  width: double.infinity,
                                  height: 18,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: white,
                                    ),
                                  ),
                                )
                              : const SizedBox(
                                  width: double.infinity,
                                  child: Text(
                                    'Lưu thay đổi',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Build activity group selection widget
  Widget _buildActivityGroupSelection({
    required BuildContext context,
    required PlaceEditReady state,
  }) {
    final activityGroups = state.activityGroups;
    final selectedGroupId = state.selectedActivityGroupId;
    final isLoading = state.isLoadingActivityGroups;
    final error = state.activityGroupError;

    // Loading state
    if (isLoading) {
      return SizedBox(
        height: 40,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 4,
          itemBuilder: (_, index) => Container(
            width: 90,
            margin: EdgeInsets.only(right: index == 3 ? 0 : 8),
            decoration: BoxDecoration(
              color: backgroundSecondary,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderPrimary),
            ),
          ),
        ),
      );
    }

    // Error state
    if (error != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                error,
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: 12,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                context
                    .read<PlaceEditBloc>()
                    .add(const PlaceEditActivityGroupsLoaded());
              },
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    // Empty state
    if (activityGroups.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundSecondary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderPrimary),
        ),
        child: const Text(
          'Chưa có nhóm hoạt động',
          style: TextStyle(color: textSecondary, fontSize: 14),
        ),
      );
    }

    // Loaded state - show activity groups as chips
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // Activity group chips
          ...activityGroups.map((group) {
            final isSelected = selectedGroupId == group.id;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _buildActivityChip(
                text: group.displayName,
                isSelected: isSelected,
                onTap: group.id != null
                    ? () {
                        context
                            .read<PlaceEditBloc>()
                            .add(PlaceEditActivityGroupSelected(group.id!));
                      }
                    : () {}, // No-op if id is null
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActivityChip({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : backgroundSecondary,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryColor : borderPrimary,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : textColor,
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // _buildCategorySelector removed - no longer using categories
  // Widget _buildCategorySelector(
  //   BuildContext context, {
  //   required List<Category> categories,
  //   required String? selectedCategory,
  // }) {
  //   if (categories.isEmpty) {
  //     return Container(
  //       width: double.infinity,
  //       padding: const EdgeInsets.all(16),
  //       decoration: BoxDecoration(
  //         border: Border.all(color: borderPrimary),
  //         borderRadius: BorderRadius.circular(8),
  //         color: backgroundSecondary,
  //       ),
  //       child: const Text(
  //         'Chưa có danh mục',
  //         style: TextStyle(fontSize: 14, color: textSecondary),
  //       ),
  //     );
  //   }
  //
  //   final topCategories = categories.take(5).toList();
  //   final otherCategories =
  //       categories.length > 5 ? categories.sublist(5) : <Category>[];
  //   final selectedIsOther =
  //       otherCategories.any((category) => category.name == selectedCategory);
  //
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Wrap(
  //         spacing: 8,
  //         runSpacing: 8,
  //         children: [
  //           ...topCategories.map((category) {
  //             final isSelected = category.name == selectedCategory;
  //             return CategoryTag(
  //               text: category.displayName,
  //               isSelected: isSelected,
  //               onTap: () {
  //                 context.read<PlaceEditBloc>().add(
  //                       PlaceEditCategoryChanged(category.name),
  //                     );
  //               },
  //             );
  //           }),
  //           if (otherCategories.isNotEmpty)
  //             PopupMenuButton<String>(
  //               offset: const Offset(0, 40),
  //               onSelected: (value) => context
  //                   .read<PlaceEditBloc>()
  //                   .add(PlaceEditCategoryChanged(value)),
  //               itemBuilder: (context) {
  //                 return otherCategories.map((category) {
  //                   final isSelected = category.name == selectedCategory;
  //                   return PopupMenuItem<String>(
  //                     value: category.name,
  //                     child: Row(
  //                       children: [
  //                         if (isSelected)
  //                           const Icon(Icons.check, size: 18, color: textColor),
  //                         if (isSelected) const SizedBox(width: 8),
  //                         Text(category.displayName),
  //                       ],
  //                     ),
  //                   );
  //                 }).toList();
  //               },
  //               child: CategoryTag(
  //                 text: selectedIsOther ? 'Khác... (1)' : 'Khác...',
  //                 isSelected: selectedIsOther,
  //                 onTap: null,
  //               ),
  //             ),
  //         ],
  //       ),
  //       const SizedBox(height: 8),
  //       // Category validation removed - no longer required
  //       // if (selectedCategory == null)
  //       //   const Text(
  //       //     'Vui lòng chọn danh mục',
  //       //     style: TextStyle(color: Colors.red, fontSize: 12),
  //       //   ),
  //     ],
  //   );
  // }

  Widget _buildSkeletonScreen() {
    Widget skeletonBox({double height = 16, double width = double.infinity}) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: backgroundSecondary,
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: skeletonBox(width: 150, height: 20),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            skeletonBox(height: 54),
            const SizedBox(height: 12),
            skeletonBox(height: 80),
            const SizedBox(height: 12),
            skeletonBox(height: 54),
            const SizedBox(height: 16),
            skeletonBox(height: 20, width: 120),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(
                3,
                (index) => skeletonBox(height: 32, width: 80),
              ),
            ),
            const SizedBox(height: 16),
            skeletonBox(height: 20, width: 120),
            const SizedBox(height: 8),
            Row(
              children: List.generate(
                5,
                (index) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.star,
                    size: 32,
                    color: backgroundSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            skeletonBox(height: 20, width: 120),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: List.generate(
                4,
                (index) => skeletonBox(height: 100, width: 100),
              ),
            ),
            const SizedBox(height: 24),
            skeletonBox(height: 48),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
