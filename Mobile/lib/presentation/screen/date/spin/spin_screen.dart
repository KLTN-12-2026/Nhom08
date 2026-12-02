import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/models/place.dart';
import 'package:trove/models/spin_history.dart';
import 'package:trove/presentation/widgets/card/mini_place_card.dart'
    show PlaceCardMini, PlaceCardMiniSkeleton;
import 'package:trove/presentation/widgets/card/place_card.dart' show PlaceCard;
import 'package:trove/presentation/bloc/spin/spin_bloc.dart';
import 'package:trove/presentation/bloc/spin/spin_event.dart';
import 'package:trove/presentation/bloc/spin/spin_state.dart';
import 'package:trove/presentation/bloc/bloc_factory.dart';
import 'package:trove/services/spin_history_service.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/presentation/bloc/auth/auth_bloc.dart';
import 'package:trove/presentation/bloc/auth/auth_state.dart';
import 'package:trove/presentation/widgets/dialogs/login_required_dialog.dart';

class SpinScreen extends StatefulWidget {
  const SpinScreen({super.key});

  @override
  State<SpinScreen> createState() => _SpinScreenState();
}

class _SpinScreenState extends State<SpinScreen> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final TabController _tabController;
  late Animation<double> _rotation;
  bool _spinning = false;
  Place? _selectedPlace;
  final SpinHistoryService _historyService = SpinHistoryService();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _rotation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart),
    );
    _tabController = TabController(length: 2, vsync: this);
    _initHistoryService();
  }

  Future<void> _initHistoryService() async {
    await _historyService.init();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _spin(BuildContext blocContext) {
    if (_spinning) return;
    final state = blocContext.read<SpinBloc>().state;
    final wheelItems = state is SpinLoaded ? state.wheelItems : <Place>[];

    if (wheelItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thêm địa điểm vào vòng quay'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final random = math.Random();
    final spins = 3 + random.nextInt(3); // 3-5 full spins
    final targetIndex = random.nextInt(wheelItems.length);
    final sweep = (2 * math.pi) / wheelItems.length;

    // Align center of target slice to the top pointer (angle = 0)
    final targetAngle = (targetIndex + 0.5) * sweep;
    final total = (spins * 2 * math.pi) + targetAngle;

    _rotation = Tween<double>(
      begin: _rotation.value % (2 * math.pi),
      end: total,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart),
    );

    setState(() {
      _spinning = true;
      _selectedPlace = wheelItems[targetIndex];
    });

    _controller
      ..reset()
      ..forward().whenComplete(() {
        if (!mounted) return;
        setState(() {
          _spinning = false;
        });
        // Lưu lịch sử vào Hive
        if (_selectedPlace != null) {
          _historyService.addSpinHistory(_selectedPlace!);
        }
        _showResultDialog();
      });
  }

  Place? _getPlaceAtPointer(List<Place> wheelItems, double rotationAngle) {
    if (wheelItems.isEmpty) return null;

    // Pointer is at top (angle = -π/2 or 3π/2 in 0-2π range)
    // Slices are drawn starting from -π/2 (top)
    // After rotation, slice i's center is at: -π/2 + i*sweep + sweep/2 + rotation

    final sweep = (2 * math.pi) / wheelItems.length;
    final pointerAngle =
        3 * math.pi / 2; // Top position in 0-2π range (270 degrees)

    // Normalize rotation to 0-2π range
    final normalizedRotation =
        (rotationAngle % (2 * math.pi) + 2 * math.pi) % (2 * math.pi);

    // Find which slice's center is closest to pointer
    double minDistance = double.infinity;
    int closestIndex = 0;

    for (int i = 0; i < wheelItems.length; i++) {
      // Center angle of slice i after rotation
      final sliceCenter =
          (-math.pi / 2 + i * sweep + sweep / 2 + normalizedRotation) %
              (2 * math.pi);

      // Calculate angular distance (handle wrap-around)
      double distance = (sliceCenter - pointerAngle).abs();
      if (distance > math.pi) {
        distance = 2 * math.pi - distance;
      }

      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
    }

    return wheelItems[closestIndex];
  }

  void _showPlaceDialog(Place place) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'place_info',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, animation, secondaryAnimation) {
        return const SizedBox.shrink();
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final scale = Tween<double>(begin: 0.8, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        );
        return Center(
          child: ScaleTransition(
            scale: scale,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 280,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _getPlaceEmoji(place),
                      style: const TextStyle(fontSize: 42),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      place.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (place.address.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        place.address,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFC107),
                          foregroundColor: Colors.black87,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'OK',
                          style: TextStyle(fontWeight: FontWeight.w700),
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

  void _showResultDialog() {
    final place = _selectedPlace;
    if (place == null) return;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'result',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, animation, secondaryAnimation) {
        return const SizedBox.shrink();
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final scale = Tween<double>(begin: 0.8, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        );
        return Center(
          child: ScaleTransition(
            scale: scale,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 280,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _getPlaceEmoji(place),
                      style: const TextStyle(fontSize: 42),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Bạn đã chọn được',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      place.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFC107),
                          foregroundColor: Colors.black87,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'OK',
                          style: TextStyle(fontWeight: FontWeight.w700),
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

  String _getPlaceEmoji(Place place) {
    // Map category to emoji
    final categoryName = place.categoryDisplayName.toLowerCase();
    if (categoryName.contains('pizza') || categoryName.contains('italian')) {
      return '🍕';
    } else if (categoryName.contains('cafe') ||
        categoryName.contains('coffee')) {
      return '☕';
    } else if (categoryName.contains('ramen') ||
        categoryName.contains('noodle')) {
      return '🍜';
    } else if (categoryName.contains('cinema') ||
        categoryName.contains('movie')) {
      return '🎬';
    } else if (categoryName.contains('beach') || categoryName.contains('sea')) {
      return '🏖️';
    } else if (categoryName.contains('mall') ||
        categoryName.contains('shopping')) {
      return '🛍️';
    } else if (categoryName.contains('restaurant') ||
        categoryName.contains('nhà hàng')) {
      return '🍽️';
    } else if (categoryName.contains('bar') || categoryName.contains('pub')) {
      return '🍺';
    }
    return '📍';
  }

  void _handleWheelTap(BuildContext context) {
    // Kiểm tra auth trước khi mở sheet
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthSuccess) {
      // Chưa đăng nhập, show dialog
      showLoginRequiredDialog(context);
      return;
    }
    // Đã đăng nhập, mở sheet
    _showAddPlaceSheet(context);
  }

  void _showAddPlaceSheet(BuildContext blocContext) {
    // Load favorite places when opening bottom sheet
    final spinBloc = BlocProvider.of<SpinBloc>(blocContext);
    if (!spinBloc.isClosed) {
      final currentState = spinBloc.state;
      // Chỉ refresh lần đầu hoặc khi chưa có dữ liệu để không reset wheelItems đã chọn
      final shouldRefresh = currentState is! SpinLoaded;
      spinBloc.add(LoadFavoritePlacesEvent(refresh: shouldRefresh));
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return BlocProvider.value(
          value: spinBloc,
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.65,
            minChildSize: 0.4,
            maxChildSize: 0.9,
            builder: (context, scrollController) {
              return BlocBuilder<SpinBloc, SpinState>(
                builder: (context, state) {
                  if (state is SpinLoading) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.black12,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Thêm địa điểm vào vòng quay',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: ListView.separated(
                              controller: scrollController,
                              itemCount: 5, // Show 5 skeleton items
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                return const PlaceCardMiniSkeleton();
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is SpinError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline,
                                size: 48, color: Colors.red[400]),
                            const SizedBox(height: 16),
                            Text(
                              state.message,
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                BlocProvider.of<SpinBloc>(context).add(
                                    LoadFavoritePlacesEvent(refresh: true));
                              },
                              child: const Text('Thử lại'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (state is SpinLoaded) {
                    final favoritePlaces = state.favoritePlaces;
                    final wheelItems = state.wheelItems;

                    if (favoritePlaces.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.favorite_border,
                                  size: 48, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'Chưa có địa điểm yêu thích',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Hãy thêm địa điểm yêu thích để sử dụng vòng quay',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: Colors.grey[500], fontSize: 12),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  GoRouter.of(blocContext).go(AppRoutes.places);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: Colors.black87,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Text(
                                  'Đi đến địa điểm',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.black12,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Thêm địa điểm vào vòng quay',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Chọn tất cả
                                  if (favoritePlaces.isNotEmpty &&
                                      favoritePlaces.length !=
                                          wheelItems.length)
                                    TextButton(
                                      onPressed: () {
                                        final bloc =
                                            BlocProvider.of<SpinBloc>(context);
                                        if (!bloc.isClosed) {
                                          bloc.add(AddAllPlacesToWheelEvent());
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Đã thêm ${favoritePlaces.length} địa điểm'),
                                              behavior:
                                                  SnackBarBehavior.floating,
                                              duration:
                                                  const Duration(seconds: 1),
                                            ),
                                          );
                                        }
                                      },
                                      child: const Text(
                                        'Chọn tất cả',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  // Xóa tất cả
                                  if (wheelItems.isNotEmpty)
                                    TextButton(
                                      onPressed: () {
                                        BlocProvider.of<SpinBloc>(context)
                                            .add(ClearWheelEvent());
                                      },
                                      child: const Text(
                                        'Xóa tất cả',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: ListView.separated(
                              controller: scrollController,
                              itemCount: favoritePlaces.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final place = favoritePlaces[index];
                                final isInWheel =
                                    wheelItems.any((p) => p.id == place.id);
                                return PlaceCardMini(
                                  place: place,
                                  onAdd: () {
                                    if (isInWheel) {
                                      BlocProvider.of<SpinBloc>(context).add(
                                          RemovePlaceFromWheelEvent(place));
                                    } else {
                                      BlocProvider.of<SpinBloc>(context)
                                          .add(AddPlaceToWheelEvent(place));
                                    }
                                  },
                                  showAdded: isInWheel,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return const Center(
                    child: Text('Không có dữ liệu'),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildWheelTab(Color colorPrimary, Color colorPrimaryDark) {
    return Stack(
      children: [
        Column(
          children: [
            const SizedBox(height: 6),
            // Title
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 3.0),
              child: Column(
                children: [
                  RichText(
                    textAlign: TextAlign.start,
                    text: TextSpan(
                      children: [
                        const TextSpan(
                          text: "MẤY NÍ KHÔNG PHẢI ",
                          style: TextStyle(
                            fontSize: 30,
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                          ),
                        ),
                        TextSpan(
                          text: "\"CẢI\"",
                          style: TextStyle(
                            fontSize: 40,
                            color: primaryColor,
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                          ),
                        ),
                        const TextSpan(
                          text: " NHAU",
                          style: TextStyle(
                            fontSize: 30,
                            color: Colors.black,
                            fontWeight: FontWeight.w900,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Wheel
            Expanded(
              child: Center(
                child: BlocBuilder<SpinBloc, SpinState>(
                  builder: (context, state) {
                    final wheelItems =
                        state is SpinLoaded ? state.wheelItems : <Place>[];

                    return GestureDetector(
                      onTap: () => _handleWheelTap(context),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _controller,
                            builder: (_, __) {
                              return Transform.rotate(
                                angle: _rotation.value,
                                child: _Wheel(
                                  places: wheelItems,
                                  colorLight: colorPrimary,
                                  colorDark: colorPrimaryDark,
                                ),
                              );
                            },
                          ),
                          // Center hub
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Container(
                              margin: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border:
                                    Border.all(color: Colors.white, width: 2),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          // Pointer at the top
                          Positioned(
                            top: 8,
                            child: GestureDetector(
                              onTap: () {
                                final currentRotation = _rotation.value;
                                final placeAtPointer = _getPlaceAtPointer(
                                  wheelItems,
                                  currentRotation,
                                );
                                if (placeAtPointer != null) {
                                  _showPlaceDialog(placeAtPointer);
                                }
                              },
                              child: _Pointer(color: blackPrimary),
                            ),
                          ),
                          // Overlay message when empty
                          if (wheelItems.isEmpty)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.9),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.casino_outlined,
                                          size: 48, color: blackPrimary),
                                      const SizedBox(height: 12),
                                      Text(
                                        'Chưa có địa điểm',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          'Chạm vòng quay để thêm ngay',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.grey[800],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Placeholder for spin button (actual button is in Stack above)
            const SizedBox(height: 60),
          ],
        ),
        // Dog GIF positioned at bottom left corner of screen
        Builder(
          builder: (context) {
            final screenWidth = MediaQuery.of(context).size.width;
            final gifWidth = screenWidth * 3 / 4;
            return Positioned(
              bottom: 0,
              left: -30,
              child: IgnorePointer(
                child: SizedBox(
                  width: gifWidth,
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Transform.flip(
                      flipX: true,
                      child: Image.asset(
                        'assets/gifs/dog_hi.gif',
                        width: gifWidth,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        // Spin button - placed after GIF to ensure it's on top
        BlocBuilder<SpinBloc, SpinState>(
          builder: (context, state) {
            final wheelItems =
                state is SpinLoaded ? state.wheelItems : <Place>[];
            final canSpin = wheelItems.isNotEmpty && !_spinning;

            return Positioned(
              bottom: 20,
              right: 20,
              child: ElevatedButton(
                onPressed: canSpin ? () => _spin(context) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorPrimary,
                  foregroundColor: Colors.black87,
                  elevation: 2,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 44, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Text(
                  'Quay luôn 🎯',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildHistoryTab() {
    return FutureBuilder<Box<SpinHistory>>(
      future: Hive.openBox<SpinHistory>('spin_history'),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final box = snapshot.data!;
        return ValueListenableBuilder<Box<SpinHistory>>(
          valueListenable: box.listenable(),
          builder: (context, box, _) {
            final history = _historyService.getSpinHistory();

            if (history.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.history, size: 64, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(
                      'Chưa có lịch sử quay',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Các địa điểm bạn quay được sẽ hiển thị ở đây',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                // Header with clear button
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Lịch sử quay (${history.length})',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Xóa lịch sử'),
                              content: const Text(
                                  'Bạn có chắc muốn xóa toàn bộ lịch sử quay?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: const Text('Hủy'),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  child: const Text('Xóa',
                                      style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await _historyService.clearHistory();
                          }
                        },
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Xóa tất cả'),
                      ),
                    ],
                  ),
                ),
                // History list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final item = history[index];
                      final place = item.toPlace();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PlaceCard(place: place),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorPrimary = const Color(0xFFFFC107); // amber
    final colorPrimaryDark = const Color(0xFFFFB300);

    return BlocProvider(
      create: (context) => blocFactory.createSpinBloc(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4.0, vertical: 4.0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios,
                              color: Colors.black),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        Expanded(
                          child: TabBar(
                            controller: _tabController,
                            labelColor: colorPrimary,
                            unselectedLabelColor: Colors.grey,
                            indicatorColor: colorPrimary,
                            tabs: const [
                              Tab(text: 'Vòng quay'),
                              Tab(text: 'Lịch sử'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Tab Bar View
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // Tab 1: Wheel
                        _buildWheelTab(colorPrimary, colorPrimaryDark),
                        // Tab 2: History
                        _buildHistoryTab(),
                      ],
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

class _Wheel extends StatelessWidget {
  final List<Place> places;
  final Color colorLight;
  final Color colorDark;

  const _Wheel({
    required this.places,
    required this.colorLight,
    required this.colorDark,
  });

  @override
  Widget build(BuildContext context) {
    const double size = 300;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(colors: [Colors.white, Colors.white]),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
          ),
        ],
      ),
      child: CustomPaint(
        painter:
            _WheelPainter(places: places, light: colorLight, dark: colorDark),
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  final List<Place> places;
  final Color light;
  final Color dark;

  _WheelPainter(
      {required this.places, required this.light, required this.dark});

  String _getPlaceEmoji(Place place) {
    // categories hoặc displayName có thể null/rỗng, tránh dùng null-assertion trực tiếp
    final firstCategory =
        (place.categories != null && place.categories!.isNotEmpty)
            ? place.categories!.first
            : null;
    final rawName = firstCategory?.displayName ?? place.name;
    final categoryName = rawName.toLowerCase();
    if (categoryName.contains('pizza') || categoryName.contains('italian')) {
      return '🍕';
    } else if (categoryName.contains('cafe') ||
        categoryName.contains('coffee')) {
      return '☕';
    } else if (categoryName.contains('ramen') ||
        categoryName.contains('noodle')) {
      return '🍜';
    } else if (categoryName.contains('cinema') ||
        categoryName.contains('movie')) {
      return '🎬';
    } else if (categoryName.contains('beach') || categoryName.contains('sea')) {
      return '🏖️';
    } else if (categoryName.contains('mall') ||
        categoryName.contains('shopping')) {
      return '🛍️';
    } else if (categoryName.contains('restaurant') ||
        categoryName.contains('nhà hàng')) {
      return '🍽️';
    } else if (categoryName.contains('bar') || categoryName.contains('pub')) {
      return '🍺';
    }
    return '📍';
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;

    // Outer rim
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = dark.withOpacity(0.9);
    canvas.drawCircle(center, radius - 3, rimPaint);

    if (places.isEmpty) return;

    final sweep = (2 * math.pi) / places.length;
    final bgPaint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < places.length; i++) {
      final start = i * sweep - math.pi / 2; // start from top
      bgPaint.color = i.isEven ? light : dark.withOpacity(0.9);

      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(
          Rect.fromCircle(center: center, radius: radius - 8),
          start,
          sweep,
          false,
        )
        ..close();
      canvas.drawPath(path, bgPaint);

      // Draw label (emoji + title)
      final midAngle = start + sweep / 2;
      final labelRadius = radius * 0.63;
      final labelOffset = Offset(
        center.dx + labelRadius * math.cos(midAngle),
        center.dy + labelRadius * math.sin(midAngle),
      );

      final emoji = _getPlaceEmoji(places[i]);

      // Calculate max width for text based on sweep angle and radius
      // Use chord length formula: 2 * radius * sin(angle/2)
      final maxTextWidth =
          2 * labelRadius * math.sin(sweep / 2) * 0.8; // 0.8 for padding

      final textPainterEmoji = TextPainter(
        text: TextSpan(
          text: emoji,
          style: const TextStyle(fontSize: 14),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final textPainter = TextPainter(
        text: TextSpan(
          text: places[i].name,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        maxLines: 2,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: maxTextWidth);

      // Position text centered at labelOffset
      final emojiOffset = Offset(
        labelOffset.dx - textPainterEmoji.width / 2,
        labelOffset.dy -
            textPainterEmoji.height / 2 -
            textPainter.height / 2 -
            8,
      );
      final titleOffset = Offset(
        labelOffset.dx - textPainter.width / 2,
        labelOffset.dy - textPainter.height / 2 + 6,
      );
      textPainterEmoji.paint(canvas, emojiOffset);
      textPainter.paint(canvas, titleOffset);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _Pointer extends StatelessWidget {
  final Color color;
  const _Pointer({required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PointerPainter(color),
      size: const Size(18, 18),
    );
  }
}

class _PointerPainter extends CustomPainter {
  final Color color;
  _PointerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawShadow(path, Colors.black54, 2, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
