import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as ApiMode;
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/presentation/screen/account/account_screen.dart';
import 'package:trove/presentation/widgets/api_mode_badge.dart';
import 'package:trove/presentation/widgets/app_version/app_version.dart';
import 'package:trove/presentation/widgets/button/black_button.dart';
import 'package:trove/presentation/widgets/custom_app_bar.dart';
import '../../../../core/config/themes/app_colors.dart';

class RequireLoginWidget extends StatelessWidget {
  const RequireLoginWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: 'Bạn cần đăng nhập'),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                // Card chứa GIF
                Container(
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      // GIF cá
                      Image.asset(
                        'assets/gifs/cat_loading.gif',
                        width: 200,
                        height: 200,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 4),
                      // Text yêu cầu đăng nhập
                      Text(
                        'Vui lòng đăng nhập để tiếp tục',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                          color: textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      // Text yêu cầu đăng nhập
                      BlackButton(
                        text: 'Đăng nhập',
                        onPressed: () {
                          context.push(AppRoutes.auth);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppVersionWidget()
                // Nút đăng nhập
              ],
            ),
          ),
        ),
      ),
    );
  }
}
