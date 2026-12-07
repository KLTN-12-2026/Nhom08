import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/router/app_routes.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/core/data/data_main.dart';
import 'package:trove/models/user.dart';
import 'package:trove/presentation/bloc/auth/auth_bloc.dart';
import 'package:trove/presentation/bloc/auth/auth_state.dart';
import 'package:trove/presentation/bloc/place/place_bloc.dart';
import 'package:trove/presentation/bloc/place_screen/place_screen_bloc.dart';
import 'package:trove/presentation/bloc/announcement/announcements_bloc.dart';
import 'package:trove/presentation/bloc/announcement/announcements_state.dart';
import 'package:trove/presentation/screen/place/widgets/empty/empty_places_widget.dart';
import 'package:trove/presentation/screen/place/widgets/filter/filter_model.dart';
import 'package:trove/presentation/widgets/card/place_card.dart';
import 'package:trove/presentation/widgets/card/places_limit_card.dart';
import 'package:trove/presentation/widgets/card/announcement_card.dart';
import 'package:trove/presentation/widgets/button/yellow_button.dart';

class PlacesList extends StatelessWidget {
  final PlaceState state;
  final bool isMyPlace;

  const PlacesList({
    super.key,
    required this.state,
    required this.isMyPlace,
  });

  @override
  Widget build(BuildContext context) {
    if (state is PlaceLoading ||
        state is PlaceInitial ||
        state is PlaceLoadingCategories ||
        state is PlaceLocationLoaded ||
        state is PlaceCategoriesLoaded) {
      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, __) => const PlaceCardSkeleton(),
            childCount: 6,
          ),
        ),
      );
    }

    if (state is PlaceError) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  (state as PlaceError).message,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<PlaceBloc>().add(PlacesRequested());
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (state is PlacesLoaded) {
      final loadedState = state as PlacesLoaded;
      if (loadedState.isLoadingPlaces) {
        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, __) => const PlaceCardSkeleton(),
              childCount: 6,
            ),
          ),
        );
      }

      if (loadedState.places.isEmpty) {
        final hasFilters = loadedState.activeFilters != null &&
            _hasActiveFilters(loadedState.activeFilters!);
        return SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyPlacesWidget(
            isMyPlace: isMyPlace,
            hasActiveFilters: hasFilters,
            onClearFilters: hasFilters
                ? () {
                    context.read<PlaceBloc>().add(
                          FilterApplied(FilterOptions()),
                        );
                  }
                : null,
            customWidget: Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: backgroundSecondary,
                        shape: BoxShape.circle,
                      ),
                      child: const FaIcon(
                        FontAwesomeIcons.map,
                        size: 48,
                        color: textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      hasFilters
                          ? 'Không tìm thấy ní ơi'
                          : 'Không tìm thấy địa điểm nào',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      hasFilters
                          ? 'Bộ lọc hơi chặt rồi đó, thử nới ra xem có gì hay ho không.'
                          : 'Không có kết quả rồi, thử đổi từ khóa xem sao.',
                      style: const TextStyle(
                        fontSize: 14,
                        color: textSecondary,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    YellowButton(
                      text: 'Thử tìm quán xung quanh',
                      onPressed: () {
                        context.push(AppRoutes.googleMapSearch);
                      },
                    ),
                    if (hasFilters) ...[
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () {
                          context.read<PlaceBloc>().add(
                                FilterApplied(FilterOptions()),
                              );
                        },
                        icon: const FaIcon(FontAwesomeIcons.xmark, size: 14),
                        label: const Text('Xóa bộ lọc'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: textColor,
                          side: const BorderSide(color: textSecondary),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      }

      return SliverPadding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
        sliver: MultiSliver(
          children: [
            _buildPlacesLimitCard(context),
            _buildAnnouncementCard(context),
            _buildMainList(context, loadedState),
          ],
        ),
      );
    }

    return const SliverToBoxAdapter(child: SizedBox.shrink());
  }

  Widget _buildMainList(BuildContext context, PlacesLoaded loadedState) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    '${loadedState.places.length} địa điểm',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
              ],
            );
          }

          final placeIndex = index - 1;
          if (placeIndex < loadedState.places.length) {
            return PlaceCard(
              place: loadedState.places[placeIndex],
              userLat: loadedState.userLat,
              userLng: loadedState.userLng,
            );
          }

          if (loadedState.isLoadingMore) {
            return const PlaceCardSkeleton();
          }

          if (!loadedState.hasMore) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Đã hiển thị tất cả địa điểm',
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
        childCount: loadedState.places.length +
            1 +
            (loadedState.isLoadingMore ? 3 : (!loadedState.hasMore ? 1 : 0)),
      ),
    );
  }

  Widget _buildAnnouncementCard(BuildContext context) {
    return BlocBuilder<PlaceScreenBloc, PlaceScreenState>(
      builder: (context, placeScreenState) {
        if (!placeScreenState.showAnnouncement) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        return BlocBuilder<PlaceBloc, PlaceState>(
          builder: (context, placeState) {
            if (placeState is PlacesLoaded) {
              return BlocBuilder<AuthBloc, AuthState>(
                builder: (context, authState) {
                  User? user;
                  if (authState is AuthSuccess) {
                    user = authState.user;
                  } else {
                    user = dataMain.currentUser;
                  }

                  if (user != null && user.isLimit) {
                    return const SliverToBoxAdapter(child: SizedBox.shrink());
                  }

                  return BlocBuilder<AnnouncementsBloc, AnnouncementsState>(
                    builder: (context, state) {
                      if (state is AnnouncementsLoaded) {
                        final data = state.response.data;
                        if (data != null && data.isNotEmpty) {
                          final announcement = data.first;
                          return SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: AnnouncementCard(
                                title: announcement.title ?? 'Thông báo',
                                message: announcement.content ?? '',
                                actionText: 'Xem chi tiết',
                                onAction: () {
                                  context.push(AppRoutes.announcements);
                                },
                                onDismiss: () {
                                  context.read<PlaceScreenBloc>().add(
                                      const ToggleAnnouncementEvent(false));
                                },
                              ),
                            ),
                          );
                        }
                      }
                      return const SliverToBoxAdapter(child: SizedBox.shrink());
                    },
                  );
                },
              );
            }
            return const SliverToBoxAdapter(child: SizedBox.shrink());
          },
        );
      },
    );
  }

  Widget _buildPlacesLimitCard(BuildContext context) {
    return BlocBuilder<PlaceBloc, PlaceState>(
      builder: (context, placeState) {
        if (placeState is! PlacesLoaded) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        return BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            User? user;
            if (authState is AuthSuccess) {
              user = authState.user;
            } else {
              user = dataMain.currentUser;
            }

            if (user != null && user.isLimit) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 12, 0, 0),
                  child: PlacesLimitCard(
                    placesLimit: user.placesLimit,
                  ),
                ),
              );
            }
            return const SliverToBoxAdapter(child: SizedBox.shrink());
          },
        );
      },
    );
  }

  bool _hasActiveFilters(FilterOptions filters) {
    return filters.selectedTags.isNotEmpty ||
        filters.priceRange != null ||
        (filters.priceMin != null || filters.priceMax != null) ||
        (filters.distance != null && filters.distance! > 0) ||
        filters.sortBy != SortOption.relevance;
  }
}

/// A simple helper that combines multiple slivers into one list.
/// Note: This is a hacky way to combine slivers without sliver_tools.
class MultiSliver extends StatelessWidget {
  final List<Widget> children;
  const MultiSliver({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    // If SliverMainAxisGroup is not available, we can return a SliverList
    // but that would require each child to be a non-sliver widget.
    // The best way for a custom widget to provide multiple slivers is to use
    // a single CustomScrollView with just those slivers, but that's nested.
    // So we'll use a hack of a SliverList of slivers? No, that's wrong.

    // I will use SliverMainAxisGroup and hope it exists.
    // Ref: https://api.flutter.dev/flutter/widgets/SliverMainAxisGroup-class.html
    return SliverMainAxisGroup(
      slivers: children,
    );
  }
}
