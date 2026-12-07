// splash_screen.dart
import 'package:flutter/material.dart';
import 'package:trove/presentation/bloc/auth/auth_bloc.dart';
import '../../../core/config/themes/app_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/presentation/bloc/splash/splash_bloc.dart';
import 'package:trove/presentation/bloc/splash/splash_state.dart';
import 'package:trove/presentation/bloc/bloc_factory.dart';
import 'package:trove/presentation/bloc/announcement/announcements_event.dart';

class SplashScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => blocFactory.createSplashBloc(context.read<AuthBloc>()),
        ),
        BlocProvider(
          create: (_) {
            print('📢 SplashScreen: Creating AnnouncementsBloc');
            final bloc = blocFactory.createAnnouncementsBloc();
            print('📢 SplashScreen: Dispatching FetchAnnouncements event');
            bloc.add(FetchAnnouncements());
            return bloc;
          },
        ),
      ],
      child: BlocListener<SplashBloc, SplashState>(
        listener: (context, state) {
          if (state is SplashNavigateToOnboarding) {
            // 🎯 Tạm thời chuyển về auth (chưa có onboarding screen)
            print("🚀 SplashScreen: Navigating to auth (onboarding not ready)");
            context.go(AppRoutes.auth);
          } else if (state is SplashNavigateToAuth) {
            // 🔐 Chuyển đến màn đăng nhập
            print("🔐 SplashScreen: Navigating to auth");
            context.go(AppRoutes.auth);
          } else if (state is SplashNavigateToHome) {
            // 🏠 Chuyển đến màn chính (đã đăng nhập)
            print("🏠 SplashScreen: Navigating to home");
            context.go(AppRoutes.places);
          }
        },
        child: Scaffold(
          backgroundColor: primaryColor,
          body: Stack(
            children: [
              // Nội dung ở trên
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 60, 28, 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Tên app
                        const Text(
                          'Trove',
                          style: TextStyle(
                            fontSize: 52,
                            fontWeight: FontWeight.w900,
                            color: primaryBlack,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Đi đâu hôm nay?',
                          style: TextStyle(
                            fontSize: 30,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Splash image sát dưới
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Center(
                  child: Image.asset(
                    'assets/images/splash.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) =>
                        const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                    ),
                  ),
                ),
              ),

              // Version / footer
              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    '© Tev - Trove',
                    style: TextStyle(color: textSecondary, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
