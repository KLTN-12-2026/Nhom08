import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/presentation/screen/place/widgets/filter/filter_model.dart';
import 'package:trove/presentation/screen/place/widgets/price_widget.dart';
import 'package:trove/presentation/widgets/button/primary_button.dart';
import 'package:trove/presentation/widgets/tags/category_tag.dart';
import 'package:trove/presentation/widgets/tags/yellow_tag.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:trove/presentation/bloc/filter_sheet/filter_sheet_bloc.dart';
import 'package:trove/presentation/bloc/bloc_factory.dart';

class FilterSortSheet extends StatelessWidget {
  final Function(FilterOptions) onApplyFilters;
  final FilterOptions? initialFilters;

  const FilterSortSheet({
    Key? key,
    required this.onApplyFilters,
    this.initialFilters,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => blocFactory.createFilterSheetBloc(
        initialFilters: initialFilters,
      ),
      child: _FilterSortSheetContent(onApplyFilters: onApplyFilters),
    );
  }
}

class _FilterSortSheetContent extends StatelessWidget {
  final Function(FilterOptions) onApplyFilters;

  const _FilterSortSheetContent({required this.onApplyFilters});

  // Danh sách tags mặc định
  static const List<String> _availableTags = [
    'Gần đây',
    'Phổ biến',
    'Đánh giá cao',
    'Mới nhất',
    'Giá tốt',
    'Nổi bật',
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FilterSheetBloc, FilterSheetState>(
      builder: (context, state) {
        if (state is! FilterSheetLoaded) {
          return const Center(child: CircularProgressIndicator());
        }

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Chọn nơi bạn muốn đê',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.close),
                      color: Colors.black,
                    )
                  ],
                ),
              ),

              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPriceRange(context, state),
                      const SizedBox(height: 12),
                      _buildDistance(context, state),
                      // const SizedBox(height: 12),
                      // _buildCategory(context, state),
                      const SizedBox(height: 12),
                      _buildActivityGroups(context, state),
                      const SizedBox(height: 12),
                      // _buildTags(context, state),
                      // const SizedBox(height: 12),

                      // Apply Button
                      SizedBox(
                        width: double.infinity,
                        child: PrimaryButton(
                          onPressed: () {
                            // Đảm bảo nếu checkbox không được tick thì distance = 0
                            final filtersToApply = state.filters.copyWith(
                              distance: state.useDistanceFilter
                                  ? state.filters.distance
                                  : 0,
                            );

                            onApplyFilters(filtersToApply);
                            // Đợi một frame để đảm bảo event được dispatch trước khi pop
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              Navigator.pop(context);
                            });
                          },
                          child: const Text(
                            'Áp dụng bộ lọc',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPriceRange(BuildContext context, FilterSheetLoaded state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const FaIcon(
              FontAwesomeIcons.wallet,
              size: 18,
              color: Colors.black,
            ),
            const SizedBox(width: 8),
            const Text(
              'Tình trạng túi tiền',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (state.isLoadingActivityGroups)
          const _PriceWidgetSkeleton()
        else
          PriceWidget(
            selectedPrice: state.selectedPriceRange,
            onPriceSelected: (priceRange) {
              context
                  .read<FilterSheetBloc>()
                  .add(PriceRangeChanged(priceRange));
            },
          )
      ],
    );
  }

  Widget _buildDistance(BuildContext context, FilterSheetLoaded state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const FaIcon(
              FontAwesomeIcons.locationArrow,
              size: 18,
              color: Colors.black,
            ),
            const SizedBox(width: 8),
            const Text(
              'Khoảng cách',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const Spacer(),
            Checkbox(
              value: state.useDistanceFilter,
              onChanged: (value) {
                context.read<FilterSheetBloc>().add(
                      DistanceFilterToggled(value ?? false),
                    );
              },
              activeColor: const Color(0xFFFFBF1C),
            ),
          ],
        ),
        Opacity(
          opacity: state.useDistanceFilter ? 1.0 : 0.5,
          child: Row(
            children: [
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: const Color(0xFFFFBF1C),
                    inactiveTrackColor: Colors.grey.shade300,
                    thumbColor: Colors.grey.shade700,
                    overlayColor: const Color(0xFFFFBF1C).withOpacity(0.2),
                    trackHeight: 4,
                    disabledActiveTrackColor: Colors.grey.shade400,
                    disabledThumbColor: Colors.grey.shade500,
                  ),
                  child: Slider(
                    value: (state.filters.distance ?? 0) > 0
                        ? (state.filters.distance ?? 0).toDouble()
                        : 5.0,
                    min: 1,
                    max: 50,
                    divisions: 49,
                    onChanged: state.useDistanceFilter
                        ? (value) {
                            context.read<FilterSheetBloc>().add(
                                  DistanceChanged(value.round()),
                                );
                          }
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${(state.filters.distance ?? 0) > 0 ? state.filters.distance : 5} km',
                style: TextStyle(
                  fontSize: 13,
                  color: state.useDistanceFilter ? Colors.black : Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityGroups(BuildContext context, FilterSheetLoaded state) {
    // Debug: Log the state we're receiving

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const FaIcon(
              FontAwesomeIcons.peopleGroup,
              size: 18,
              color: Colors.black,
            ),
            const SizedBox(width: 8),
            const Text(
              'Hoạt động',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const Spacer(),
            if (state.isLoadingActivityGroups)
              const SizedBox(
                height: 16,
                width: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (state.activityGroups.isNotEmpty)
              TextButton(
                onPressed: () {
                  context.read<FilterSheetBloc>().add(
                        const ActivityGroupsCleared(),
                      );
                },
                child: const Text('Bỏ chọn'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (state.isLoadingActivityGroups)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(
              4,
              (index) => const _CategoryTagSkeleton(),
            ),
          )
        else if (state.activityGroupError != null)
          Container(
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
                  state.activityGroupError!,
                  style: TextStyle(
                    color: Colors.red.shade400,
                    fontSize: 12,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      context.read<FilterSheetBloc>().add(
                            const ActivityGroupsRequested(),
                          );
                    },
                    child: const Text('Thử lại'),
                  ),
                ),
              ],
            ),
          )
        else
          Builder(
            builder: (context) {
              // Filter groups that have valid IDs
              final validGroups = state.activityGroups
                  .where((group) => group.id != null)
                  .toList();

              if (validGroups.isEmpty) {
                return const Text(
                  'Chưa có nhóm hoạt động nào.',
                  style: TextStyle(color: Colors.grey),
                );
              }

              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // "Tất cả" option - khi chọn sẽ xóa tất cả filter
                  CategoryTag(
                    text: 'Tất cả',
                    isSelected: state.selectedActivityGroupIds.isEmpty,
                    onTap: () {
                      // Clear tất cả activity groups đã chọn
                      context.read<FilterSheetBloc>().add(
                            const ActivityGroupsCleared(),
                          );
                    },
                  ),
                  // Các activity groups khác
                  for (final group in validGroups)
                    CategoryTag(
                      text: group.displayName,
                      isSelected:
                          state.selectedActivityGroupIds.contains(group.id!),
                      onTap: () {
                        context.read<FilterSheetBloc>().add(
                              ActivityGroupToggled(group.id!),
                            );
                      },
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _buildTags(BuildContext context, FilterSheetLoaded state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const FaIcon(
              FontAwesomeIcons.tags,
              size: 18,
              color: Colors.black,
            ),
            const SizedBox(width: 8),
            const Text(
              'Tags',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _availableTags.map((tag) {
            final isSelected = state.filters.selectedTags.contains(tag);
            return YellowSelectedTag(
              text: tag,
              isSelected: isSelected,
              onTap: () {
                context.read<FilterSheetBloc>().add(TagToggled(tag));
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _CategoryTagSkeleton extends StatelessWidget {
  const _CategoryTagSkeleton();

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      width: 90,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}

class _PriceWidgetSkeleton extends StatelessWidget {
  const _PriceWidgetSkeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        3,
        (index) => Expanded(
          child: Container(
            margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
            height: 70, // Height matching PriceWidget button
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}
