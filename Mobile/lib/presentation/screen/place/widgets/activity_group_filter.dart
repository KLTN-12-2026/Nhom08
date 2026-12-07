import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/core/config/themes/app_colors.dart';
import 'package:trove/presentation/bloc/place/place_bloc.dart';
import 'package:trove/presentation/bloc/activity_group/activity_group_bloc.dart';
import 'package:trove/presentation/widgets/tags/category_tag.dart';
import 'package:trove/presentation/screen/place/widgets/filter/filter_model.dart';
import 'package:trove/data/response/plan/activity_groups_response.dart';

class ActivityGroupFilter extends StatelessWidget {
  final PlaceState state;

  const ActivityGroupFilter({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    int? selectedId;
    if (state is PlacesLoaded &&
        (state as PlacesLoaded).activeFilters != null) {
      final ids = (state as PlacesLoaded).activeFilters!.activityGroupIds;
      selectedId = ids.isNotEmpty ? ids.first : null;
    }

    return BlocBuilder<ActivityGroupBloc, ActivityGroupState>(
      builder: (context, activityState) {
        if (activityState is ActivityGroupLoading ||
            activityState is ActivityGroupInitial) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 5,
                  itemBuilder: (_, index) => Container(
                    width: 100,
                    margin: EdgeInsets.only(right: index == 4 ? 0 : 8),
                    decoration: BoxDecoration(
                      color: backgroundSecondary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        if (activityState is ActivityGroupError) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Không thể tải nhóm hoạt động',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activityState.message,
                      style: TextStyle(
                        color: Colors.red.shade400,
                        fontSize: 12,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          context
                              .read<ActivityGroupBloc>()
                              .add(const ActivityGroupsRequested());
                          context
                              .read<PlaceBloc>()
                              .add(const PlacesRequested());
                        },
                        child: const Text('Thử lại'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (activityState is! ActivityGroupLoaded ||
            activityState.groups.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        final groups = activityState.groups;

        return SliverToBoxAdapter(
          key: ValueKey('activity_filter_$selectedId'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      CategoryTag(
                        key: ValueKey('activity_all_$selectedId'),
                        text: 'Tất cả',
                        isSelected: selectedId == null,
                        onTap: () {
                          final placeBloc = context.read<PlaceBloc>();
                          final updatedFilters = FilterOptions(
                            activityGroupIds: {},
                          );
                          placeBloc.add(FilterApplied(updatedFilters));
                        },
                      ),
                      const SizedBox(width: 8),
                      // Phim tag - navigates to Movie screen
                      CategoryTag(
                        key: const ValueKey('activity_movie'),
                        text: 'Phim',
                        isSelected: false,
                        onTap: () {
                          context.push('/movies');
                        },
                      ),
                      const SizedBox(width: 8),
                      for (int i = 0; i < groups.length; i++) ...[
                        Builder(
                          key: ValueKey(
                              'activity_builder_${groups[i].id}_$selectedId'),
                          builder: (context) {
                            final isSelected = selectedId == groups[i].id;
                            return CategoryTag(
                              key: ValueKey(
                                  'activity_${groups[i].id}_$selectedId'),
                              text: groups[i].displayName,
                              isSelected: isSelected,
                              onTap: () {
                                _onActivityGroupSelected(
                                  context,
                                  state,
                                  groups[i],
                                );
                              },
                            );
                          },
                        ),
                        if (i < groups.length - 1) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onActivityGroupSelected(
      BuildContext context, PlaceState state, ActivityGroup group) {
    if (group.id == null) return;

    final placeBloc = context.read<PlaceBloc>();

    Set<int> currentIds = {};
    if (state is PlacesLoaded && state.activeFilters != null) {
      currentIds = Set<int>.from(state.activeFilters!.activityGroupIds);
    }

    final updatedIds = <int>{};
    if (!currentIds.contains(group.id!)) {
      updatedIds.add(group.id!);
    }

    final updatedFilters = FilterOptions(
      activityGroupIds: updatedIds,
    );
    placeBloc.add(FilterApplied(updatedFilters));
  }
}
