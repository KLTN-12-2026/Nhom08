import 'package:flutter/material.dart';
import 'package:trove/core/config/themes/app_colors.dart';

class DetailPlanSkeleton extends StatefulWidget {
  const DetailPlanSkeleton({super.key});

  @override
  State<DetailPlanSkeleton> createState() => _DetailPlanSkeletonState();
}

class _DetailPlanSkeletonState extends State<DetailPlanSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _colorAnimation = ColorTween(
      begin: Colors.grey.shade200,
      end: Colors.grey.shade100,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundPrimary,
      body: AnimatedBuilder(
        animation: _colorAnimation,
        builder: (context, child) {
          return Column(
            children: [
              // Header Image
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(color: _colorAnimation.value),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      // Meta Cards
                      Container(
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(
                                  child: _buildSkeletonBox(
                                      width: double.infinity, height: 60)),
                              const SizedBox(width: 16),
                              Expanded(
                                  child: _buildSkeletonBox(
                                      width: double.infinity, height: 60)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Itinerary Title
                      _buildSkeletonBox(width: 200, height: 24),
                      const SizedBox(height: 16),
                      // Itinerary List
                      Expanded(
                        child: ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: 3,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 16),
                          itemBuilder: (_, __) => Container(
                            height: 140,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                _buildSkeletonBox(
                                    width: 54, height: 54, borderRadius: 16),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildSkeletonBox(
                                          width: double.infinity, height: 20),
                                      const SizedBox(height: 8),
                                      _buildSkeletonBox(width: 200, height: 16),
                                      const SizedBox(height: 12),
                                      _buildSkeletonBox(width: 100, height: 16),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSkeletonBox({
    required double width,
    double? height,
    double borderRadius = 8,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: _colorAnimation.value,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}
