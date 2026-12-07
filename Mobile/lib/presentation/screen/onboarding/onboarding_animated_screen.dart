import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class OnboardingAnimatedScreen extends StatefulWidget {
  const OnboardingAnimatedScreen({super.key});

  @override
  State<OnboardingAnimatedScreen> createState() =>
      _OnboardingAnimatedScreenState();
}

class _OnboardingAnimatedScreenState extends State<OnboardingAnimatedScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _iconController;
  late AnimationController _scaleController;

  final List<OnboardingSlide> _slides = [
    OnboardingSlide(
      icon: FontAwesomeIcons.mapLocationDot,
      title: 'Khám Phá',
      subtitle: 'Địa Điểm Mới',
      description:
          'Tìm kiếm hàng ngàn địa điểm ăn uống, giải trí tuyệt vời xung quanh bạn',
      primaryColor: primary500,
      secondaryColor: lemon,
    ),
    OnboardingSlide(
      icon: FontAwesomeIcons.calendarDays,
      title: 'Lập Kế Hoạch',
      subtitle: 'Thông Minh',
      description:
          'AI giúp bạn tạo kế hoạch hoàn hảo cho mọi chuyến đi và hoạt động',
      primaryColor: bffBlue,
      secondaryColor: sky,
    ),
    OnboardingSlide(
      icon: FontAwesomeIcons.solidHeart,
      title: 'Chia Sẻ',
      subtitle: 'Trải Nghiệm',
      description:
          'Lưu yêu thích và chia sẻ những địa điểm tuyệt vời với cộng đồng',
      primaryColor: hustle,
      secondaryColor: blush,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _iconController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });

    // Restart animations
    _iconController.reset();
    _scaleController.reset();
    _iconController.forward();
    _scaleController.forward();
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _finishOnboarding() {
    // TODO: Save onboarding completed flag to SharedPreferences
    context.go('/auth');
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_currentPage];

    return Scaffold(
      backgroundColor: white,
      body: SafeArea(
        child: Stack(
          children: [
            // Animated background gradient
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    slide.primaryColor.withOpacity(0.08),
                    slide.secondaryColor.withOpacity(0.05),
                    white,
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),

            Column(
              children: [
                // Header with skip button
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Logo
                      const Text(
                        'Trove',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),

                      // Skip button
                      TextButton(
                        onPressed: _finishOnboarding,
                        child: const Text(
                          'Bỏ qua',
                          style: TextStyle(
                            color: textSecondary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // PageView
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: _onPageChanged,
                    itemCount: _slides.length,
                    itemBuilder: (context, index) {
                      return _buildSlide(_slides[index]);
                    },
                  ),
                ),

                // Bottom section
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Page indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _slides.length,
                          (index) => _buildDot(index),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Navigation buttons
                      Row(
                        children: [
                          // Back button
                          if (_currentPage > 0)
                            Expanded(
                              child: SizedBox(
                                height: 56,
                                child: OutlinedButton(
                                  onPressed: _previousPage,
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: borderPrimary,
                                      width: 2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: const Text(
                                    'Quay lại',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (_currentPage > 0) const SizedBox(width: 12),

                          // Next/Get started button
                          Expanded(
                            flex: _currentPage == 0 ? 1 : 2,
                            child: SizedBox(
                              height: 56,
                              child: ElevatedButton(
                                onPressed: _nextPage,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: primaryBlack,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _currentPage == _slides.length - 1
                                          ? 'Bắt Đầu Ngay'
                                          : 'Tiếp Theo',
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      _currentPage == _slides.length - 1
                                          ? Icons.check_circle
                                          : Icons.arrow_forward,
                                      size: 22,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlide(OnboardingSlide slide) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated icon
          ScaleTransition(
            scale: CurvedAnimation(
              parent: _scaleController,
              curve: Curves.elasticOut,
            ),
            child: RotationTransition(
              turns: Tween<double>(begin: 0, end: 1).animate(
                CurvedAnimation(
                  parent: _iconController,
                  curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
                ),
              ),
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      slide.primaryColor.withOpacity(0.15),
                      slide.secondaryColor.withOpacity(0.1),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: slide.primaryColor.withOpacity(0.2),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: Container(
                  margin: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: white,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: FaIcon(
                      slide.icon,
                      size: 72,
                      color: slide.primaryColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 56),

          // Animated title
          FadeTransition(
            opacity: _scaleController,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: _scaleController,
                  curve: Curves.easeOut,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    slide.title,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: primaryBlack,
                      height: 1.1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    slide.subtitle,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: slide.primaryColor,
                      height: 1.1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Animated description
          FadeTransition(
            opacity: _scaleController,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.5),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: _scaleController,
                  curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: Text(
                slide.description,
                style: const TextStyle(
                  fontSize: 17,
                  color: textSecondary,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    final isActive = index == _currentPage;
    final slide = _slides[index];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 5),
      width: isActive ? 40 : 10,
      height: 10,
      decoration: BoxDecoration(
        color: isActive ? slide.primaryColor : borderPrimary,
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}

class OnboardingSlide {
  final FaIconData icon;
  final String title;
  final String subtitle;
  final String description;
  final Color primaryColor;
  final Color secondaryColor;

  OnboardingSlide({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.primaryColor,
    required this.secondaryColor,
  });
}
