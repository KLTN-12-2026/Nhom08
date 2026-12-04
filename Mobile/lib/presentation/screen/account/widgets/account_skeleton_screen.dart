import 'package:flutter/material.dart';
import 'package:trove/core/config/themes/app_colors.dart' as AppColors;
import '../../../../core/config/themes/app_colors.dart';

class AccountScreenSkeleton extends StatelessWidget {
  const AccountScreenSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
          color: AppColors.backgroundSecondary,
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _UserInfoCardSkeleton(),
              const SizedBox(height: 12),
              _ActionListSkeleton(),
              const SizedBox(height: 12),
              _LogoutCardSkeleton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserInfoCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: backgroundSecondary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                height: 20,
                decoration: BoxDecoration(
                  color: backgroundSecondary,
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 150,
                height: 16,
                decoration: BoxDecoration(
                  color: backgroundSecondary,
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionListSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(6, (index) {
        return Column(
          children: [
            ListTile(
              minTileHeight: 0,
              leading: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: backgroundSecondary,
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
              ),
              title: Container(
                width: double.infinity,
                height: 14,
                decoration: BoxDecoration(
                  color: backgroundSecondary,
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
              ),
              subtitle: Container(
                margin: const EdgeInsets.only(top: 6),
                width: 200,
                height: 12,
                decoration: BoxDecoration(
                  color: backgroundSecondary,
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
              ),
            ),
            if (index < 5) const Divider(),
          ],
        );
      }),
    );
  }
}

class _LogoutCardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 0,
      leading: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: backgroundSecondary,
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
      title: Container(
        width: 120,
        height: 16,
        decoration: BoxDecoration(
          color: backgroundSecondary,
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
    );
  }
}
