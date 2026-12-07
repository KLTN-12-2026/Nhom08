import 'package:flutter/material.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/core/config/themes/app_colors.dart' as AppColors;

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 80,
                color: textSecondary,
              ),
              const SizedBox(height: 24),
              const Text(
                'Không có kết nối Internet',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Vui lòng kiểm tra lại kết nối mạng của bạn và thử lại.',
                style: TextStyle(
                  fontSize: 16,
                  color: textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              // Optional: Add a retry button if needed, though the bloc will auto-detect reconnection
            ],
          ),
        ),
      ),
    );
  }
}
