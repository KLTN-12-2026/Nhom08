import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/presentation/bloc/in_app/in_app_bloc.dart';
import 'package:trove/presentation/bloc/in_app/in_app_event.dart';
import 'package:trove/presentation/bloc/in_app/in_app_state.dart';
import 'package:trove/presentation/widgets/snackbar/app_snack.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => InAppBloc()..add(const LoadInAppPackagesEvent()),
      child: const _PremiumScreenContent(),
    );
  }
}

class _PremiumScreenContent extends StatelessWidget {
  const _PremiumScreenContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: primaryBlack),
          onPressed: () => context.pop(),
        ),
      ),
      body: BlocConsumer<InAppBloc, InAppState>(
        listener: (context, state) {
          if (state is InAppPurchaseSuccess) {
            context.success('Đăng ký thành công! 🎉');
            context.pop();
          } else if (state is InAppPurchaseError) {
            context.error(state.message);
          }
        },
        builder: (context, state) {
          if (state is InAppLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is InAppError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: const TextStyle(fontSize: 16, color: textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context
                          .read<InAppBloc>()
                          .add(const LoadInAppPackagesEvent());
                    },
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }

          if (state is InAppLoaded) {
            return _buildContent(context, state);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, InAppLoaded state) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const FaIcon(
                      FontAwesomeIcons.crown,
                      size: 48,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Nâng cấp lên Premium',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: primaryBlack,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Trải nghiệm đầy đủ các tính năng cao cấp',
                    style: TextStyle(
                      fontSize: 16,
                      color: textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Features
            _buildFeaturesList(),
            const SizedBox(height: 32),

            // Packages
            ...state.packages.map((package) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildPackageCard(context, package),
                )),
            const SizedBox(height: 16),

            // Restore button
            Center(
              child: TextButton(
                onPressed: () {
                  context.read<InAppBloc>().add(const RestorePurchasesEvent());
                },
                child: const Text(
                  'Khôi phục gói đã mua',
                  style: TextStyle(
                    color: textSecondary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Terms
            const Text(
              'Khi đăng ký, bạn đồng ý với điều khoản sử dụng và chính sách quyền riêng tư của chúng tôi.',
              style: TextStyle(
                fontSize: 12,
                color: textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesList() {
    final features = [
      {
        'icon': FontAwesomeIcons.infinity,
        'text': 'Tạo kế hoạch không giới hạn'
      },
      {
        'icon': FontAwesomeIcons.mapLocationDot,
        'text': 'Lưu địa điểm yêu thích không giới hạn'
      },
      {
        'icon': FontAwesomeIcons.wandMagicSparkles,
        'text': 'Truy cập các tính năng mới sớm nhất'
      },
      {'icon': FontAwesomeIcons.circleXmark, 'text': 'Không có quảng cáo'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: features.map((feature) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: FaIcon(
                  feature['icon'] as FaIconData,
                  size: 20,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  feature['text'] as String,
                  style: TextStyle(
                    fontSize: 15,
                    color: primaryBlack,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPackageCard(BuildContext context, ProPackage package) {
    return BlocBuilder<InAppBloc, InAppState>(
      builder: (context, state) {
        final isPurchasing = state is InAppPurchasing;

        return Container(
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(16),
            border: package.isPopular
                ? Border.all(color: primaryColor, width: 2)
                : Border.all(color: Colors.grey.shade200),
            boxShadow: package.isPopular
                ? [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isPurchasing
                  ? null
                  : () {
                      context.read<InAppBloc>().add(
                            PurchasePackageEvent(package.id),
                          );
                    },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Popular badge
                    if (package.isPopular)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'PHỔ BIẾN NHẤT',
                          style: TextStyle(
                            color: white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    if (package.isPopular) const SizedBox(height: 12),

                    // Title
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            package.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: primaryBlack,
                            ),
                          ),
                        ),
                        if (isPurchasing)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Price
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          package.price,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            package.period,
                            style: const TextStyle(
                              fontSize: 16,
                              color: textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Description
                    if (package.description != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        package.description!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: textSecondary,
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Subscribe button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isPurchasing
                            ? null
                            : () {
                                context.read<InAppBloc>().add(
                                      PurchasePackageEvent(package.id),
                                    );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: package.isPopular
                              ? primaryColor
                              : Colors.grey.shade700,
                          foregroundColor: white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: isPurchasing
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(white),
                                ),
                              )
                            : const Text(
                                'Đăng ký ngay',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
