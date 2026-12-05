import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:trove/presentation/screen/place/widgets/empty/empty_places_widget.dart';
import 'package:trove/presentation/widgets/custom_app_bar.dart';

import '../../../core/config/router/app_routes.dart';
import '../../../core/config/themes/app_colors.dart';
import '../../../data/response/place/favorite_place_list_response.dart';
import '../../../models/place.dart';
import '../../../models/media_item.dart';
import '../../../data/response/plan/activity_groups_response.dart';
import '../../widgets/card/place_card.dart' show PlaceCard, PlaceCardSkeleton;
import '../../bloc/favorite/favorite_bloc.dart';
import '../../bloc/favorite/favorite_event.dart';
import '../../bloc/favorite/favorite_state.dart';
import '../../bloc/activity_group/activity_group_bloc.dart';
import '../../bloc/bloc_factory.dart';
import '../../widgets/input/primary_input.dart';
import '../../widgets/tags/category_tag.dart';
import '../../widgets/snackbar/app_snack.dart';

class FavoritePlacesScreen extends StatefulWidget {
  const FavoritePlacesScreen({super.key});

  @override
  State<FavoritePlacesScreen> createState() => _FavoritePlacesScreenState();
}

class _FavoritePlacesScreenState extends State<FavoritePlacesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  BuildContext? _blocContext;
  int? _selectedCategoryId;

  BuildContext get _ctx => _blocContext ?? context;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      final state = _ctx.read<FavoriteBloc>().state;
      if (state is FavoriteLoaded && state.hasMoreData && !state.isSearching) {
        _currentPage++;
        _ctx.read<FavoriteBloc>().add(
              LoadFavoritesEvent(page: _currentPage, refresh: false),
            );
      }
    }
  }

  void _onSearchChanged(String query) {
    if (query.trim().isEmpty) {
      _ctx.read<FavoriteBloc>().add(ClearSearchEvent());
    } else {
      _ctx.read<FavoriteBloc>().add(SearchFavoritesEvent(query));
    }
  }

  Widget _buildActivityGroupFilter(
      BuildContext context, ActivityGroupState state) {
    if (state is ActivityGroupLoading || state is ActivityGroupInitial) {
      return Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          itemBuilder: (_, i) => Container(
            width: 80,
            height: 32,
            margin: EdgeInsets.only(right: i < 4 ? 8 : 0),
            decoration: BoxDecoration(
              color: backgroundSecondary,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      );
    }

    List<ActivityGroup>? groups;
    if (state is ActivityGroupLoaded) {
      groups = state.groups;
    }

    if (groups == null || groups.isEmpty) {
      return const SizedBox.shrink();
    }

    final allGroups = [
      ActivityGroup(
          id: 0, key: 'all', displayName: 'Tất cả', categories: const []),
      ...groups,
    ];

    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (int i = 0; i < allGroups.length; i++) ...[
              CategoryTag(
                key: ValueKey(
                  'activity_group_${allGroups[i].id}_$_selectedCategoryId',
                ),
                text: allGroups[i].displayName,
                isSelected:
                    (_selectedCategoryId == null && allGroups[i].id == 0) ||
                        (_selectedCategoryId == allGroups[i].id),
                onTap: () {
                  setState(() {
                    final id = allGroups[i].id == 0 ? null : allGroups[i].id;
                    _selectedCategoryId = id;
                  });
                },
              ),
              if (i < allGroups.length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          blocFactory.createFavoriteBloc()..add(LoadFavoritesEvent()),
      child: Builder(
        builder: (ctx) {
          _blocContext = ctx;
          return Scaffold(
            appBar: CustomAppBar(
              backgroundColor: backgroundPrimary,
              elevation: 0,
              title: 'Quán guột',
            ),
            body: Column(
              children: [
                // Search bar
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  color: backgroundPrimary,
                  child: StatefulBuilder(
                    builder: (context, setState) {
                      return PrimaryInput(
                        controller: _searchController,
                        hintText: 'Tìm kiếm địa điểm yêu thích...',
                        onChanged: (value) {
                          setState(() {});
                          _onSearchChanged(value);
                        },
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                  ctx.read<FavoriteBloc>().add(
                                        ClearSearchEvent(),
                                      );
                                },
                              )
                            : const Icon(Icons.search),
                      );
                    },
                  ),
                ),
                // Category Filter
                BlocProvider(
                  create: (context) => blocFactory.createActivityGroupBloc()
                    ..add(const ActivityGroupsRequested()),
                  child: BlocBuilder<ActivityGroupBloc, ActivityGroupState>(
                    builder: (context, activityGroupState) {
                      return _buildActivityGroupFilter(
                          context, activityGroupState);
                    },
                  ),
                ),
                // Content
                Expanded(
                  child: BlocConsumer<FavoriteBloc, FavoriteState>(
                    listener: (context, state) {
                      if (state is FavoriteRemoved) {
                        context.error(state.message);
                      } else if (state is FavoriteRemoveError) {
                        context.error(state.message);
                      }
                    },
                    builder: (context, state) {
                      return _buildBody(state);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(FavoriteState state) {
    if (state is FavoriteLoading) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: List.generate(6, (index) => const PlaceCardSkeleton()),
      );
    }

    if (state is FavoriteError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
            const SizedBox(height: 16),
            Text(
              'Có lỗi xảy ra',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.red[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              style: TextStyle(color: textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                _currentPage = 1;
                _ctx.read<FavoriteBloc>().add(
                      LoadFavoritesEvent(refresh: true),
                    );
              },
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    if (state is FavoriteLoaded) {
      if (state.favorites.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                state.isSearching ? Icons.search_off : Icons.favorite_border,
                size: 64,
                color: textSecondary,
              ),
              const SizedBox(height: 16),
              Text(
                state.isSearching
                    ? 'Không tìm thấy kết quả'
                    : 'Chưa có địa điểm yêu thích',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.isSearching
                    ? 'Thử tìm kiếm với từ khóa khác'
                    : 'Hãy khám phá và thêm các địa điểm yêu thích của bạn',
                style: TextStyle(color: textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              if (!state.isSearching)
                ElevatedButton(
                  onPressed: () => context.push(AppRoutes.places),
                  child: const Text('Khám phá địa điểm'),
                ),
            ],
          ),
        );
      }

      // Filter favorites by selected category
      final filteredFavorites = _selectedCategoryId == null
          ? state.favorites
          : state.favorites
              .where(
                (favorite) => favorite.place.categoryId == _selectedCategoryId,
              )
              .toList();

      if (filteredFavorites.isEmpty && _selectedCategoryId != null) {
        return EmptyPlacesWidget(
          isMyPlace: false,
          hasActiveFilters: _selectedCategoryId != null,
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          _currentPage = 1;
          _ctx.read<FavoriteBloc>().add(LoadFavoritesEvent(refresh: true));
        },
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: filteredFavorites.length +
              (state.hasMoreData && !state.isSearching ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == filteredFavorites.length) {
              // Loading indicator for pagination
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final favorite = filteredFavorites[index];
            return _buildFavoriteCard(favorite, state);
          },
        ),
      );
    }

    return const Center(child: Text('Không có dữ liệu'));
  }

  Widget _buildFavoriteCard(FavoritePlaceItem favorite, FavoriteLoaded state) {
    final place = favorite.place;
    final placeModel = _toPlaceModel(place);
    return Dismissible(
      key: ValueKey('favorite_${favorite.id}_${favorite.placeId}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red[100],
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.centerRight,
        child: const FaIcon(FontAwesomeIcons.trashCan, color: Colors.red),
      ),
      confirmDismiss: (direction) async {
        bool? confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.favorite_border, color: Colors.red[600]),
                const SizedBox(width: 8),
                const Text('Xóa khỏi yêu thích'),
              ],
            ),
            content: Text(
              'Bạn có chắc chắn muốn xóa "${place.name}" khỏi danh sách yêu thích?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Hủy'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[600],
                ),
                child: const Text('Xóa', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
        return confirm ?? false;
      },
      onDismissed: (_) {
        _ctx.read<FavoriteBloc>().add(RemoveFavoriteEvent(favorite.placeId));
      },
      child: Column(children: [PlaceCard(place: placeModel)]),
    );
  }

  Place _toPlaceModel(PlaceInfo p) {
    DateTime created;
    try {
      created = DateTime.parse(p.createdAt);
    } catch (_) {
      created = DateTime.now();
    }
    return Place(
      id: p.id.toString(),
      name: p.name,
      description: p.description,
      address: p.address,
      latitude: p.latitude,
      longitude: p.longitude,
      rating: p.rating,
      images: p.images
          .asMap()
          .entries
          .map((entry) => MediaItem(id: entry.key, url: entry.value))
          .toList(),
      createdAt: created,
      createdBy: p.userId.toString(),
      isFavorited: p.isFavorited,
    );
  }
}
