import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/services/auth_service.dart';
import 'package:trove/data/data_sources/local/app_prefs.dart';
import '../../../core/data/data_main.dart';
import 'splash_event.dart';
import 'splash_state.dart';
import '../auth/auth_bloc.dart';
import '../auth/auth_event.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  final AppPreferences _appPreferences;
  final AuthService _authService;
  final AuthBloc _authBloc;

  SplashBloc({
    required AuthService authService,
    required AuthBloc authBloc,
    required AppPreferences appPreferences,
  })  : _authService = authService,
        _authBloc = authBloc,
        _appPreferences = appPreferences,
        super(SplashInitial()) {
    on<CheckOnboardingStatus>(_onCheckOnboardingStatus);
    add(CheckOnboardingStatus()); // Gửi event ngay khi khởi tạo
  }

  Future<void> _onCheckOnboardingStatus(
      CheckOnboardingStatus event, Emitter<SplashState> emit) async {
    try {
      final isViewed = await _appPreferences.isOnBoardingScreenViewed();
      print("📱 SplashBloc: Onboarding đã xem: $isViewed");

      // // Nếu chưa xem Onboarding → hiển thị onboarding
      // if (!isViewed) {
      //   print("🎯 SplashBloc: Chưa xem onboarding → chuyển về auth");
      //   emit(SplashNavigateToOnboarding());
      //   return;
      // }

      // Thêm timeout để tránh treo (ví dụ API không phản hồi)
      final me = await _authService
          .getCurrentUser()
          .timeout(const Duration(seconds: 6), onTimeout: () => null);

      if (me != null) {
        // ✅ Save user info to DataMain for global access
        dataMain.setUserInfo(me);

        // ✅ Restore AuthBloc state
        _authBloc.add(AuthRestoreSession(user: me));

        emit(SplashNavigateToHome()); // 🏠 Đã login → vào home
      } else {
        print(
            "🔐 SplashBloc: Chưa đăng nhập hoặc token hết hạn → chuyển về auth");
        // emit(SplashNavigateToAuth()); // 🔐 Chưa login → màn login
      }
      emit(SplashNavigateToHome());
    } catch (e) {
      print("❌ SplashBloc error: $e");
      emit(SplashNavigateToAuth()); // Lỗi → về màn login
    }
  }
}
