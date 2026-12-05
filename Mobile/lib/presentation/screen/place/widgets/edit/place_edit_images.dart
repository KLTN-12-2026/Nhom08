import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/presentation/bloc/place/place_edit/place_edit_bloc.dart';

class ExistingImagesGrid extends StatelessWidget {
  final List<int> ids;
  final List<String> urls;
  final int placeId;
  const ExistingImagesGrid(
      {super.key,
      required this.ids,
      required this.urls,
      required this.placeId});

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: List.generate(urls.length, (i) {
        return Stack(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                border: Border.all(color: borderPrimary),
                borderRadius: BorderRadius.circular(8),
              ),
              clipBehavior: Clip.hardEdge,
              child: Image.network(urls[i],
                  width: 100, height: 100, fit: BoxFit.cover),
            ),
            Positioned(
              right: 2,
              top: 2,
              child: InkWell(
                onTap: () {
                  // Remove from UI only, no API call
                  // Actual deletion happens when user submits the form
                  context
                      .read<PlaceEditBloc>()
                      .add(PlaceEditExistingImageRemovedLocally(index: i));
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.all(4),
                  child: const Icon(Icons.close, color: Colors.white, size: 18),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class NewImagesGrid extends StatelessWidget {
  final List<File?> selectedImages;
  final bool canAddMore;
  final VoidCallback onAddTapped;
  final void Function(BuildContext, int) showSourceDialog;

  const NewImagesGrid({
    super.key,
    required this.selectedImages,
    required this.canAddMore,
    required this.onAddTapped,
    required this.showSourceDialog,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        ...selectedImages.where((f) => f != null).map((file) => Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                border: Border.all(color: borderPrimary),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  file!,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ),
            )),
        if (canAddMore)
          GestureDetector(
            onTap: onAddTapped,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                border: Border.all(
                    color: Colors.grey.shade300, style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(8),
                color: backgroundSecondary,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.add_photo_alternate_outlined, size: 30),
                  SizedBox(height: 4),
                  Text('Thêm ảnh', style: TextStyle(fontSize: 10)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
