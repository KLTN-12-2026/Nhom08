import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/presentation/widgets/button/black_button.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/data/response/place/place_model.dart';
import 'package:trove/models/place.dart';
import 'package:trove/models/media_item.dart';
import 'package:trove/presentation/bloc/account/account_bloc.dart';
import 'package:trove/presentation/bloc/bloc_factory.dart';
import 'package:trove/presentation/widgets/card/place_card.dart';
import 'package:trove/presentation/widgets/snackbar/app_snack.dart';
import 'package:trove/presentation/widgets/api_mode_badge.dart';

class MyPostsScreen extends StatelessWidget {
  const MyPostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => blocFactory.createAccountBloc()
        ..add(const LoadMyPlacesEvent(page: 1, status: '0')),
      child: const _MyPostsView(),
    );
  }
}

class _MyPostsView extends StatefulWidget {
  const _MyPostsView();

  @override
  State<_MyPostsView> createState() => _MyPostsViewState();
}

class _MyPostsViewState extends State<_MyPostsView>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      final state = context.read<AccountBloc>().state;
      if (state is MyPlacesLoaded && state.hasMore && !state.isLoadingMore) {
        context.read<AccountBloc>().add(
              LoadMyPlacesEvent(
                page: state.page + 1,
                status: state.status,
              ),
            );
      }
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      final status = _tabController.index == 0 ? '0' : '1';
      context.read<AccountBloc>().add(
            LoadMyPlacesEvent(
              page: 1,
              status: status,
            ),
          );
    }
  }

  Future<void> _onRefresh() async {
    final state = context.read<AccountBloc>().state;
    String status = '0';
    if (state is MyPlacesLoaded) {
      status = state.status;
    }
    context.read<AccountBloc>().add(
          LoadMyPlacesEvent(
            page: 1,
            status: status,
          ),
        );
  }

  Future<bool> _confirmDelete(int placeId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa bài viết'),
        content: const Text('Bạn có chắc muốn xóa bài viết này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa', style: TextStyle(color: errorColor)),
          ),
        ],
      ),
    );
    if (ok == true) {
      if (mounted) {
        context.read<AccountBloc>().add(DeleteMyPlaceEvent(placeId: placeId));
      }
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Đã đăng',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: backgroundPrimary,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ApiModeBadge(),
              TabBar(
                controller: _tabController,
                labelColor: textColor,
                indicatorColor: secondaryColor,
                tabs: const [
                  Tab(text: 'Đang chờ duyệt'),
                  Tab(text: 'Đã đăng'),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.placeCreate),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<AccountBloc, AccountState>(
        listener: (context, state) {
          if (state is MyPlacesError) {
            context.error(state.message);
          } else if (state is MyPlaceDeleteSuccess) {
            context.push(AppRoutes.places);
            context.success('Đã xóa bài viết');
            // Refresh list after delete
            _onRefresh();
          }
        },
        builder: (context, state) {
          if (state is MyPlacesLoading) {
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: 6,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (_, __) => const PlaceCardSkeleton(),
            );
          }

          if (state is MyPlacesLoaded) {
            if (state.places.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [_buildNoPostCard(context)],
              );
            }

            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: state.places.length + 1,
                itemBuilder: (context, index) {
                  if (index >= state.places.length) {
                    if (state.isLoadingMore) {
                      // Hiển thị skeleton loading khi load thêm
                      return Column(
                        children: const [
                          SizedBox(height: 16),
                          PlaceCardSkeleton(),
                          SizedBox(height: 12),
                          PlaceCardSkeleton(),
                        ],
                      );
                    } else if (!state.hasMore) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            'Đã tải toàn bộ',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }

                  final placeModel = state.places[index];
                  final place = _convertToPlace(placeModel);

                  return Dismissible(
                    key: Key('place_${placeModel.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.only(left: 20),
                      decoration: BoxDecoration(
                        color: errorColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.delete,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    confirmDismiss: (_) => _confirmDelete(placeModel.id ?? 0),
                    child: Stack(
                      children: [
                        GestureDetector(
                          onTap: () {
                            context.push(
                              AppRoutes.places,
                            );
                          },
                          child: PlaceCard(place: place),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildActionButton(
                                icon: Icons.edit,
                                color: secondaryColor,
                                onTap: () async {
                                  final result = await context.push(
                                    AppRoutes.placeEdit
                                        .replaceFirst(':id', place.id),
                                    extra: place,
                                  );
                                  // if (result != null && mounted) {
                                  //   _onRefresh();
                                  // }
                                },
                              ),
                              const SizedBox(width: 4),
                              _buildActionButton(
                                icon: Icons.delete,
                                color: errorColor,
                                onTap: () => _confirmDelete(placeModel.id ?? 0),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withOpacity(0.9),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildNoPostCard(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      tween: Tween(begin: 1.0, end: 0.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * value),
          child: Opacity(
            opacity: 1.0 - value,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const FaIcon(
                        FontAwesomeIcons.circleInfo,
                        size: 20,
                        color: white,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Chưa có bài viết nào',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: white,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Ứng dụng cần bạn đóng góp bài đăng để có thể trải nghiệm tốt hơn',
                              style: TextStyle(fontSize: 14, color: white),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BlackButton(
                    text: 'Đăng ngay cho nóng',
                    onPressed: () => context.push(AppRoutes.placeCreate),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Place _convertToPlace(PlaceModel placeModel) {
    DateTime createdAt;
    try {
      createdAt = placeModel.createdAt != null
          ? DateTime.parse(placeModel.createdAt!)
          : DateTime.now();
    } catch (_) {
      createdAt = DateTime.now();
    }

    List<String> imageUrls = [];
    if (placeModel.images != null) {
      imageUrls = placeModel.images!
          .map((img) => img.url ?? '')
          .where((url) => url.isNotEmpty)
          .toList();
    }

    return Place(
      id: placeModel.id?.toString() ?? '',
      name: placeModel.name ?? 'No title',
      description: placeModel.description ?? '',
      address: placeModel.address ?? '',
      latitude: placeModel.latitude ?? 0.0,
      longitude: placeModel.longitude ?? 0.0,
      categoryId: placeModel.categoryId,
      rating: placeModel.rating ?? 0.0,
      images: imageUrls
          .asMap()
          .entries
          .map((entry) => MediaItem(id: entry.key, url: entry.value))
          .toList(),
      createdAt: createdAt,
      createdBy: placeModel.userId?.toString(),
      isFavorited: placeModel.isFavorited ?? false,
      price: placeModel.price,
    );
  }
}
