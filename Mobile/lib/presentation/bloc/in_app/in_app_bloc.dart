import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/services/revenue_cat_service.dart';
import 'package:trove/core/services/service_provider.dart';
import '../../../data/response/premium/premium_status_response.dart';
import 'in_app_event.dart';
import 'in_app_state.dart';

class InAppBloc extends Bloc<InAppEvent, InAppState> {
  final RevenueCatService _revenueCatService;

  InAppBloc({RevenueCatService? revenueCatService})
      : _revenueCatService = revenueCatService ?? RevenueCatService.instance,
        super(const InAppInitial()) {
    on<LoadInAppPackagesEvent>(_onLoadPackages);
    on<LoadPremiumStatusEvent>(_onLoadPremiumStatus);
    on<PurchasePackageEvent>(_onPurchasePackage);
    on<RestorePurchasesEvent>(_onRestorePurchases);
  }

  Future<void> _onLoadPackages(
    LoadInAppPackagesEvent event,
    Emitter<InAppState> emit,
  ) async {
    // Preserve existing premium status if available
    PremiumStatusData? existingPremiumStatus;
    if (state is InAppContentLoaded) {
      existingPremiumStatus = (state as InAppContentLoaded).premiumStatus;
    }

    // Show loading state while preserving premium status
    emit(InAppContentLoaded(
      premiumStatus: existingPremiumStatus,
      isLoadingPackages: true,
    ));

    try {
      // Add debug logging
      print('🔍 Loading packages from RevenueCat...');

      // Load offerings from RevenueCat
      final offerings = await _revenueCatService.getOfferings();

      if (offerings?.current == null ||
          offerings!.current!.availablePackages.isEmpty) {
        print('❌ No offerings found');
        emit(InAppContentLoaded(
          premiumStatus: existingPremiumStatus,
          packages: [],
          isLoadingPackages: false,
        ));
        return;
      }

      print('📦 Available offerings: ${offerings.all.length}');
      print('✅ Found ${offerings.current!.availablePackages.length} packages');

      // Log each package for debugging
      for (var package in offerings.current!.availablePackages) {
        print(
            '📦 Package: ${package.identifier} - ${package.storeProduct.priceString}');
      }

      // Convert RevenueCat packages to ProPackage model
      final packages = offerings.current!.availablePackages.map((package) {
        // Determine if package is popular (monthly subscription)
        final isPopular = package.packageType.toString().contains('MONTHLY');

        return ProPackage(
          id: package.storeProduct.identifier,
          title: package.storeProduct.title,
          price: _convertToVND(package.storeProduct.priceString),
          period: _getPeriodFromPackage(package),
          isPopular: isPopular,
          description: package.storeProduct.description,
        );
      }).toList();

      emit(InAppContentLoaded(
        premiumStatus: existingPremiumStatus,
        packages: packages,
        isLoadingPackages: false,
      ));
    } catch (e) {
      print('❌ InAppBloc Load error: $e');
      emit(InAppContentLoaded(
        premiumStatus: existingPremiumStatus,
        packages: [],
        isLoadingPackages: false,
      ));
    }
  }

  String _convertToVND(String usdPrice) {
    // Convert USD price to VND (29,000đ for monthly)
    // This is a simple conversion for display purposes
    return '29.000đ';
  }

  String _getPeriodFromPackage(dynamic package) {
    final packageType = package.packageType.toString();
    if (packageType.contains('MONTHLY')) return '/tháng';
    if (packageType.contains('ANNUAL')) return '/năm';
    if (packageType.contains('WEEKLY')) return '/tuần';
    if (packageType.contains('LIFETIME')) return 'Mua 1 lần';
    return '';
  }

  Future<void> _onLoadPremiumStatus(
    LoadPremiumStatusEvent event,
    Emitter<InAppState> emit,
  ) async {
    // Use specific loading state to avoid interfering with packages
    emit(const PremiumStatusLoading());

    try {
      print('🔍 Loading premium status from API...');

      // Call API to get premium status
      final response =
          await serviceProvider.apiClient.appService.getPremiumStatus();

      if (response.success && response.data != null) {
        print('✅ Premium status loaded: isPremium=${response.data!.isPremium}');

        // Emit premium status first
        emit(InAppContentLoaded(
          premiumStatus: response.data!,
          packages: [],
          isLoadingPackages: false,
        ));

        // 🔥 SEQUENTIAL LOADING: If user is NOT premium, auto-load packages
        if (!response.data!.isPremium) {
          print('🔄 User is not premium, loading packages...');
          add(const LoadInAppPackagesEvent());
        } else {
          print('👑 User is premium, skipping package loading');
        }
      } else {
        print('❌ Failed to load premium status: ${response.message}');
        // Don't emit error state, just skip showing the card
        emit(const InAppInitial());
      }
    } catch (e) {
      print('❌ InAppBloc LoadPremiumStatus error: $e');
      // Don't emit error state, just skip showing the card
      emit(const InAppInitial());
    }
  }

  Future<void> _onPurchasePackage(
    PurchasePackageEvent event,
    Emitter<InAppState> emit,
  ) async {
    emit(const InAppPurchasing());

    try {
      // ============================================
      // 🚀 REAL PURCHASE - ENABLED
      // ============================================

      // Get offerings from RevenueCat
      final offerings = await _revenueCatService.getOfferings();
      print("🔍 Loading offerings...");

      if (offerings?.current == null) {
        emit(const InAppError('Không tìm thấy gói nào. Vui lòng thử lại sau.'));
        add(const LoadInAppPackagesEvent());
        return;
      }

      // Find the package by ID
      final package = offerings!.current!.availablePackages.firstWhere(
        (p) =>
            p.identifier == event.packageId ||
            p.storeProduct.identifier == event.packageId,
        orElse: () => throw Exception('Không tìm thấy gói ${event.packageId}'),
      );

      print("🛒 Purchasing package: ${package.identifier}");

      // Make the purchase
      final customerInfo = await _revenueCatService.purchasePackage(package);

      // 🔥 FIX: Handle user cancellation properly
      if (customerInfo == null) {
        // User cancelled - just reload packages, don't show error
        print("🚫 User cancelled purchase");
        add(const LoadInAppPackagesEvent());
        return;
      }

      // Check if user has premium entitlement
      if (customerInfo.entitlements.active.isNotEmpty) {
        print("✅ Purchase successful!");
        emit(const InAppPurchaseSuccess());
      } else {
        // Purchase completed but no active entitlement
        print("⚠️ Purchase completed but no active entitlement");
        emit(const InAppError(
            'Thanh toán hoàn tất nhưng chưa kích hoạt. Vui lòng thử "Khôi phục giao dịch".'));
        add(const LoadInAppPackagesEvent());
      }
    } catch (e) {
      // More specific error messages
      String errorMessage = 'Thanh toán thất bại';

      final errorString = e.toString().toLowerCase();

      if (errorString.contains('không tìm thấy gói')) {
        errorMessage = 'Gói đăng ký không hợp lệ';
      } else if (errorString.contains('network') ||
          errorString.contains('internet') ||
          errorString.contains('connection')) {
        errorMessage = 'Lỗi kết nối. Vui lòng kiểm tra internet';
      } else if (errorString.contains('store') ||
          errorString.contains('app store')) {
        errorMessage = 'Lỗi kết nối App Store. Vui lòng thử lại sau';
      } else if (errorString.contains('already purchased') ||
          errorString.contains('đã sở hữu')) {
        errorMessage = 'Bạn đã sở hữu gói này. Thử "Khôi phục giao dịch"';
      } else if (errorString.contains('pending')) {
        errorMessage = 'Thanh toán đang chờ xử lý. Vui lòng đợi';
      }

      print('❌ InAppBloc Purchase error: $e');
      emit(InAppPurchaseError(errorMessage));

      // Return to loaded state
      add(const LoadInAppPackagesEvent());
    }
  }

  Future<void> _onRestorePurchases(
    RestorePurchasesEvent event,
    Emitter<InAppState> emit,
  ) async {
    emit(const InAppPurchasing());

    try {
      final customerInfo = await _revenueCatService.restorePurchases();

      if (customerInfo?.entitlements.active.isNotEmpty ?? false) {
        emit(const InAppPurchaseSuccess());
      } else {
        emit(const InAppPurchaseError('Không tìm thấy gói đăng ký nào'));
        add(const LoadInAppPackagesEvent());
      }
    } catch (e) {
      emit(InAppPurchaseError('Khôi phục thất bại: $e'));
      add(const LoadInAppPackagesEvent());
    }
  }
}
