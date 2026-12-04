import 'package:flutter/material.dart';
import 'package:trove/core/config/themes/app_colors.dart';

class PlanListSkeleton extends StatelessWidget {
  const PlanListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: 5,
      separatorBuilder: (_, __) => const SizedBox(height: 18),
      itemBuilder: (context, index) {
        return const PlanCardSkeleton();
      },
    );
  }
}

class PlanCardSkeleton extends StatelessWidget {
  const PlanCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            _buildSkeletonBox(width: 200, height: 20),
            const SizedBox(height: 16),

            // Budget & Estimated
            Row(
              children: [
                Expanded(
                  child: _buildSkeletonBox(width: double.infinity, height: 40),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSkeletonBox(width: double.infinity, height: 40),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Progress bar
            _buildSkeletonBox(width: double.infinity, height: 6),
            const SizedBox(height: 16),

            // Footer
            Row(
              children: [
                _buildSkeletonBox(width: 100, height: 28, borderRadius: 12),
                const Spacer(),
                _buildSkeletonBox(width: 80, height: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonBox({
    required double width,
    required double height,
    double borderRadius = 4,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
