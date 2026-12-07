import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/presentation/bloc/place/place_bloc.dart';
import 'package:trove/presentation/bloc/activity_group/activity_group_bloc.dart';
import 'package:trove/presentation/screen/place/widgets/filter/filter_model.dart';
import 'package:trove/presentation/screen/place/widgets/price_widget.dart';

class PlaceFilterChips extends StatelessWidget {
  final PlaceState state;

  const PlaceFilterChips({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    if (state is! PlacesLoaded ||
        (state as PlacesLoaded).activeFilters == null) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final filters = (state as PlacesLoaded).activeFilters!;
    if (!_hasActiveFilters(filters)) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final chips = <Widget>[];
    final activityGroupState = context.watch<ActivityGroupBloc>().state;
    final activityGroupLabels = <int, String>{};
    if (activityGroupState is ActivityGroupLoaded) {
      for (final group in activityGroupState.groups) {
        if (group.id != null) {
          activityGroupLabels[group.id!] = group.displayName;
        }
      }
    }

    // Activity group chips
    for (final id in filters.activityGroupIds) {
      final label = activityGroupLabels[id] ?? 'ID: $id';
      chips.add(_buildFilterChip(
        label,
        () {
          final newIds = Set<int>.from(filters.activityGroupIds)..remove(id);
          context.read<PlaceBloc>().add(
                FilterApplied(filters.copyWith(activityGroupIds: newIds)),
              );
        },
      ));
    }

    // Tags chips
    for (final tag in filters.selectedTags) {
      chips.add(_buildFilterChip(
        tag,
        () {
          final newTags = Set<String>.from(filters.selectedTags)..remove(tag);
          context.read<PlaceBloc>().add(
                FilterApplied(filters.copyWith(selectedTags: newTags)),
              );
        },
      ));
    }

    // Price chip
    if (filters.priceRange != null) {
      final priceLabel = {
        PriceRange.low: 'Dưới 200k',
        PriceRange.medium: '200k - 500k',
        PriceRange.high: 'Trên 500k',
      }[filters.priceRange]!;
      chips.add(_buildFilterChip(
        priceLabel,
        () {
          context.read<PlaceBloc>().add(
                FilterApplied(FilterOptions(
                  priceRange: null,
                  priceMin: null,
                  priceMax: null,
                  distance: null,
                  selectedCategoryId: null,
                  selectedTags: {},
                  activityGroupIds: {},
                  minRating: null,
                  sortBy: SortOption.relevance,
                  latitude: null,
                  longitude: null,
                )),
              );
        },
      ));
    }

    // Distance chip
    if (filters.distance != null && filters.distance! > 0) {
      chips.add(_buildFilterChip(
        'Trong ${filters.distance}km',
        () => context.read<PlaceBloc>().add(
              FilterApplied(FilterOptions(
                priceRange: filters.priceRange,
                priceMin: filters.priceMin,
                priceMax: filters.priceMax,
                distance:
                    0, // Reset to 0 as default info indicates no distance filter
                selectedCategoryId: filters.selectedCategoryId,
                selectedTags: filters.selectedTags,
                activityGroupIds: filters.activityGroupIds,
                minRating: filters.minRating,
                sortBy: filters.sortBy,
                latitude: filters.latitude,
                longitude: filters.longitude,
              )),
            ),
      ));
    }

    // Sort chip
    if (filters.sortBy != SortOption.relevance) {
      chips.add(_buildFilterChip(
        'Sắp xếp: ${filters.sortBy.displayName}',
        () => context.read<PlaceBloc>().add(
              FilterApplied(filters.copyWith(sortBy: SortOption.relevance)),
            ),
      ));
    }

    if (chips.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Wrap(spacing: 8, runSpacing: 8, children: chips),
      ),
    );
  }

  Widget _buildFilterChip(String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFBF1C).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFFBF1C), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 16, color: Colors.black87),
          ),
        ],
      ),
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
