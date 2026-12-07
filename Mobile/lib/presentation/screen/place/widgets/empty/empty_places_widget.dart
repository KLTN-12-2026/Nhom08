import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../../core/config/themes/app_colors.dart';

/// Widget hiển thị khi không tìm thấy địa điểm nào
class EmptyPlacesWidget extends StatelessWidget {
  final bool isMyPlace;
  final bool hasActiveFilters;
  final VoidCallback? onClearFilters;
  final Widget? customWidget;

  const EmptyPlacesWidget({
    Key? key,
    this.isMyPlace = false,
    this.hasActiveFilters = false,
    this.onClearFilters,
    this.customWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Nếu có customWidget, hiển thị nó
    if (customWidget != null) {
      return customWidget!;
    }

    // Widget mặc định
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: backgroundSecondary,
                shape: BoxShape.circle,
              ),
              child: FaIcon(
                FontAwesomeIcons.map,
                size: 48,
                color: textSecondary,
              ),
            ),
            const SizedBox(height: 24),

            // Title
            Text(
              _getTitle(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // Description
            Text(
              _getDescription(),
              style: TextStyle(
                fontSize: 14,
                color: textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            // Clear filters button (nếu có filter active)
            if (hasActiveFilters && onClearFilters != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onClearFilters,
                icon: const FaIcon(FontAwesomeIcons.xmark, size: 14),
                label: const Text('Xóa bộ lọc'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: textColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getTitle() {
    if (isMyPlace) {
      return 'Bạn chưa có bài viết nào';
    }
    if (hasActiveFilters) {
      return 'Không tìm thấy ní ơi';
    }
    return 'Không tìm thấy địa điểm nào';
  }

  String _getDescription() {
    if (isMyPlace) {
      return 'Tạo bài viết đầu tiên của bạn để mọi người biết bạn là ai nhé.';
    }
    if (hasActiveFilters) {
      return 'Bộ lọc hơi chặt rồi đó, thử nới ra xem có gì hay ho không.';
    }
    return 'Không có kết quả rồi, thử đổi từ khóa xem sao.';
  }
}
