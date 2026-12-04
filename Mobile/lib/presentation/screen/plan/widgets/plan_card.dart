import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/models/plan.dart';
import 'package:trove/models/place.dart';

class PlanCard extends StatelessWidget {
  final Plan plan;
  final VoidCallback? onDelete;

  const PlanCard({Key? key, required this.plan, this.onDelete})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (plan.id != null) {
          context.push(
            AppRoutes.planDetail.replaceFirst(':id', plan.id.toString()),
          );
        }
      },
      onLongPress: onDelete, // Simple long press to trigger delete callback
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail Image
              _buildThumbnail(),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title and Date
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            plan.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(plan.createdAt),
                          style: const TextStyle(
                            fontSize: 11,
                            color: textTertiary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Stats (Places & Activities)
                    Row(
                      children: [
                        _buildStatIcon(
                            Icons.place_outlined, '${plan.placeCount}'),
                        const SizedBox(width: 12),
                        _buildStatIcon(Icons.local_activity_outlined,
                            '${plan.activities.length}'),
                        if (plan.isSaved) ...[
                          const Spacer(),
                          const Icon(Icons.bookmark,
                              size: 14, color: primaryColor),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Budget Info
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: backgroundSecondary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            plan.estimatedDisplay,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: plan.isWithinBudget
                                  ? primaryColor
                                  : Colors.red,
                            ),
                          ),
                          if (plan.budgetInput != null &&
                              plan.budgetInput! > 0) ...[
                            const Text(
                              ' / ',
                              style:
                                  TextStyle(fontSize: 12, color: textTertiary),
                            ),
                            Text(
                              plan.budgetDisplay,
                              style: const TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    final imageUrl = _getPreviewImageUrl(plan);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 80,
        height: 80,
        color: backgroundSecondary,
        child: imageUrl != null
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(),
              )
            : _buildPlaceholder(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Image.asset(
      'assets/images/default_dog.jpg',
      fit: BoxFit.cover,
    );
  }

  Widget _buildStatIcon(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            color: textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String? _getPreviewImageUrl(Plan plan) {
    if (plan.places.isNotEmpty) {
      final firstPlace = plan.places.first;
      if (firstPlace is Map<String, dynamic>) {
        final media = firstPlace['media'] as List<dynamic>?;
        if (media != null && media.isNotEmpty) {
          final mediaItem = media.first;
          if (mediaItem is Map<String, dynamic>) {
            final url = mediaItem['url'] as String?;
            if (url != null && url.isNotEmpty) {
              return url.startsWith('http')
                  ? url
                  : 'https://api.trove.com/$url';
            }
          }
        }
        final images = firstPlace['images'] as List<dynamic>?;
        if (images != null && images.isNotEmpty) {
          final firstImg = images.first;
          final url = firstImg is Map ? firstImg['url'] as String? : firstImg as String?;
          if (url != null && url.isNotEmpty) {
            return url.startsWith('http') ? url : 'https://api.trove.com/$url';
          }
        }
      }
      if (firstPlace is Place) {
        if (firstPlace.images.isNotEmpty) {
          return firstPlace.images.first.getAbsoluteUrl();
        }
      }
    }
    return null;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inDays == 0) return 'Hôm nay';
    if (diff.inDays == 1) return 'Hôm qua';
    if (diff.inDays < 7) return '${diff.inDays} ngày';
    return '${date.day}/${date.month}';
  }
}
