import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/core/config/themes/app_colors.dart' as AppColors;
import 'package:trove/presentation/bloc/auth/auth_bloc.dart';
import 'package:trove/presentation/bloc/auth/auth_state.dart';
import 'package:trove/presentation/widgets/api_mode_badge.dart';
import 'package:trove/presentation/widgets/dialogs/login_required_dialog.dart';
import 'package:trove/presentation/widgets/notification/nav_bar_visibility_notification.dart';

class DateScreen extends StatefulWidget {
  const DateScreen({Key? key}) : super(key: key);

  @override
  State<DateScreen> createState() => _DateScreenState();
}

class _DateScreenState extends State<DateScreen> with TickerProviderStateMixin {
  AnimationController? _spinController;
  Animation<double>? _spinAnimation;
  bool _isSpinCardHovered = false;
  bool _isPlanCardHovered = false;

  @override
  void initState() {
    super.initState();

    // Ensure nav bar is visible when entering this screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NavBarVisibilityNotification(true).dispatch(context);
    });

    _initializeAnimation();
  }

  void _initializeAnimation() {
    _spinController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _spinAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _spinController!,
      curve: Curves.easeInOut,
    ));

    // Start continuous rotation
    _spinController!.repeat();
  }

  @override
  void dispose() {
    _spinController?.dispose();
    super.dispose();
  }

  // Responsive helper methods
  double _getResponsiveFontSize(BuildContext context, double baseSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Calculate scale factor based on screen dimensions
    // Base dimensions: 375x812 (iPhone X)
    final widthScale = screenWidth / 375;
    final heightScale = screenHeight / 812;
    final scale = (widthScale + heightScale) / 2;

    // Clamp scale to avoid extreme sizes
    final clampedScale = scale.clamp(0.8, 1.3);

    return baseSize * clampedScale;
  }

  double _getResponsiveSpacing(BuildContext context, double baseSpacing) {
    final screenHeight = MediaQuery.of(context).size.height;

    if (screenHeight < 700) {
      return baseSpacing * 0.7;
    } else if (screenHeight < 800) {
      return baseSpacing * 0.85;
    } else if (screenHeight > 900) {
      return baseSpacing * 1.2;
    }
    return baseSpacing;
  }

  double _getResponsivePadding(BuildContext context, double basePadding) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth < 360) {
      return basePadding * 0.8;
    } else if (screenWidth > 400) {
      return basePadding * 1.1;
    }
    return basePadding;
  }

  double _getResponsiveIconSize(BuildContext context, double baseSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scale = screenWidth / 375;
    return baseSize * scale.clamp(0.85, 1.2);
  }

  void _handleSpinTap(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthSuccess) {
      showLoginRequiredDialog(context);
      return;
    }
    context.push(AppRoutes.dateSpin);
  }

  void _handlePlanTap(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthSuccess) {
      showLoginRequiredDialog(context);
      return;
    }
    context.push(AppRoutes.datePlan);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenHeight < 700;
    final bottomSpacing =
        _getResponsiveSpacing(context, isSmallScreen ? 20 : 40);

    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Main content
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.only(
                      left: _getResponsivePadding(context, 16),
                    ),
                    child: const ApiModeBadge(),
                  ),
                  // Header Section
                  _buildHeader(context),

                  // Main Action Cards
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: _getResponsivePadding(context, 16),
                    ),
                    child: Column(
                      children: [
                        _buildSpinRandomPlaceCard(context),
                        SizedBox(height: _getResponsiveSpacing(context, 20)),
                        _buildPlanDateCard(context),
                        SizedBox(height: bottomSpacing),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Car image in bottom right corner
            Positioned(
              bottom: 0,
              right: -10,
              child: Container(
                width: screenWidth * 0.4,
                constraints: BoxConstraints(
                  maxWidth: screenWidth > 600 ? 120 : 100,
                ),
                child: ClipRRect(
                  child: Image.asset(
                    'assets/images/car2.png',
                    fit: BoxFit.fitWidth,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final logoSize = _getResponsiveIconSize(context, 40);
    final iconSize = _getResponsiveIconSize(context, 20);
    final titleFontSize = _getResponsiveFontSize(context, 24);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _getResponsivePadding(context, 12),
        vertical: _getResponsiveSpacing(context, 8),
      ),
      child: Row(
        children: [
          // Logo and Title
          Flexible(
            child: Row(
              children: [
                Container(
                  width: logoSize,
                  height: logoSize,
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.favorite,
                    color: primaryColor,
                    size: iconSize,
                  ),
                ),
                SizedBox(width: _getResponsiveSpacing(context, 12)),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Trove',
                        style: TextStyle(
                          color: textColor,
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalSection(BuildContext context) {
    final fontSize = _getResponsiveFontSize(context, 28);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: _getResponsivePadding(context, 16),
      ),
      child: Column(
        children: [
          Text(
            'Hãy cùng tạo nên những khoảnh khắc kỳ diệu',
            style: TextStyle(
              color: primaryColor,
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSpinRandomPlaceCard(BuildContext context) {
    final cardPadding = _getResponsivePadding(context, 20);
    final borderRadius = _getResponsiveSpacing(context, 24);
    final titleFontSize = _getResponsiveFontSize(context, 24);
    final descriptionFontSize = _getResponsiveFontSize(context, 12);
    final buttonSize = _getResponsiveIconSize(context, 60);
    final iconSize = _getResponsiveIconSize(context, 28);
    final buttonBorderRadius = _getResponsiveSpacing(context, 16);

    return MouseRegion(
      onEnter: (_) => setState(() => _isSpinCardHovered = true),
      onExit: (_) => setState(() => _isSpinCardHovered = false),
      child: GestureDetector(
        onTap: () => _handleSpinTap(context),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(cardPadding),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: _isSpinCardHovered ? primaryColor : borderPrimary,
              width: _isSpinCardHovered ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _isSpinCardHovered
                    ? primaryColor.withOpacity(0.2)
                    : Colors.black.withOpacity(0.05),
                blurRadius: _isSpinCardHovered ? 20 : 12,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quay Địa Điểm Ngẫu Nhiên',
                          style: TextStyle(
                            color: textColor,
                            fontSize: titleFontSize,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: _getResponsiveSpacing(context, 8)),
                        Text(
                          'Để số phận quyết định cuộc phiêu lưu tiếp theo',
                          style: TextStyle(
                            color: textTertiary,
                            fontSize: descriptionFontSize,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: _getResponsiveSpacing(context, 16)),
                  // Action Button with rotating icon
                  Container(
                    width: buttonSize,
                    height: buttonSize,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(buttonBorderRadius),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _spinAnimation != null
                        ? AnimatedBuilder(
                            animation: _spinAnimation!,
                            builder: (context, child) {
                              return Transform.rotate(
                                angle: _spinAnimation!.value * 2 * 3.14159,
                                child: Icon(
                                  Icons.location_on,
                                  color: Colors.white,
                                  size: iconSize,
                                ),
                              );
                            },
                          )
                        : Icon(
                            Icons.location_on,
                            color: Colors.white,
                            size: iconSize,
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanDateCard(BuildContext context) {
    final cardPadding = _getResponsivePadding(context, 20);
    final borderRadius = _getResponsiveSpacing(context, 24);
    final titleFontSize = _getResponsiveFontSize(context, 24);
    final descriptionFontSize = _getResponsiveFontSize(context, 15);
    final buttonSize = _getResponsiveIconSize(context, 60);
    final iconSize = _getResponsiveIconSize(context, 28);
    final buttonBorderRadius = _getResponsiveSpacing(context, 16);

    return MouseRegion(
      onEnter: (_) => setState(() => _isPlanCardHovered = true),
      onExit: (_) => setState(() => _isPlanCardHovered = false),
      child: GestureDetector(
        onTap: () => _handlePlanTap(context),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(cardPadding),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: _isPlanCardHovered ? primaryColor : borderPrimary,
              width: _isPlanCardHovered ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _isPlanCardHovered
                    ? primaryColor.withOpacity(0.2)
                    : Colors.black.withOpacity(0.05),
                blurRadius: _isPlanCardHovered ? 20 : 12,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lên kế hoạch',
                          style: TextStyle(
                            color: textColor,
                            fontSize: titleFontSize,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: _getResponsiveSpacing(context, 12)),
                        Text(
                          'Hẹn hò mà suy nghĩ đau cái đầu đúng không, để Trove làm cho, chỉ cần cầm tay bạn gái là xong',
                          style: TextStyle(
                            color: textTertiary,
                            fontSize: descriptionFontSize,
                            fontWeight: FontWeight.w400,
                            height: 1.5,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: _getResponsiveSpacing(context, 16)),
                  Container(
                    width: buttonSize,
                    height: buttonSize,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(buttonBorderRadius),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withOpacity(0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.event,
                      color: Colors.white,
                      size: iconSize,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
