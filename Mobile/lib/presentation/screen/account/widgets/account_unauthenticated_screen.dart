import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/presentation/widgets/api_mode_badge.dart';
import 'package:trove/presentation/widgets/app_version/app_version.dart';
import 'package:trove/presentation/widgets/button/yellow_button.dart';
import '../../../../core/config/themes/app_colors.dart';

/// Widget hiển thị khi user chưa đăng nhập trên màn Account
class AccountUnauthenticatedView extends StatelessWidget {
  const AccountUnauthenticatedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(24.0),
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const ApiModeBadge(),
                // Icon
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    height: 160,
                    child: Image.asset(
                      'assets/gifs/dog_spin.gif',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Title
                Text(
                  'Chào mừng đến với Trove',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: primaryBlack,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Description
                Text(
                  'Đăng nhập để theo dõi địa điểm yêu thích và nhiều hơn nữa',
                  style: TextStyle(
                    fontSize: 16,
                    color: textSecondary,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Login button
                SizedBox(
                  width: double.infinity,
                  child: YellowButton(
                    text: 'Đăng nhập / Đăng ký',
                    onPressed: () {
                      context.push(AppRoutes.auth);
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Center(child: AppVersionWidget()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
