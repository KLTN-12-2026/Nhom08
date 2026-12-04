import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trove/models/plan.dart';

class PlanPreviewDialog extends StatefulWidget {
  final Plan plan;
  final VoidCallback? onRegenerate;

  const PlanPreviewDialog({
    super.key,
    required this.plan,
    this.onRegenerate,
  });

  @override
  State<PlanPreviewDialog> createState() => _PlanPreviewDialogState();
}

class _PlanPreviewDialogState extends State<PlanPreviewDialog> {
  late Set<int> _selectedIndices;

  @override
  void initState() {
    super.initState();
    _selectedIndices = Set<int>.from(
      Iterable<int>.generate(widget.plan.places.length),
    );
  }

  int get _totalEstimated {
    int total = 0;
    for (int index in _selectedIndices) {
      final placeData = widget.plan.places[index];
      if (placeData is Map) {
        final price = placeData['average_price'] ?? placeData['price'] ?? 100000;
        total += (price is num ? price.toInt() : (int.tryParse(price.toString()) ?? 100000));
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      backgroundColor: Colors.white, // Clean premium white background
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      elevation: 16,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          color: Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(context),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummary(),
                      const SizedBox(height: 24),
                      if (widget.plan.dateTips != null && widget.plan.dateTips!.isNotEmpty) ...[
                        _buildSectionTitle('💡 Gợi Ý Cho Buổi Hẹn'),
                        const SizedBox(height: 12),
                        _buildDateTips(),
                        const SizedBox(height: 24),
                      ],
                      _buildSectionTitle('📍 Lịch Trình Chi Tiết'),
                      const SizedBox(height: 6),
                      const Text(
                        'Tích chọn địa điểm bạn muốn giữ lại trong kế hoạch:',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildPlacesList(),
                    ],
                  ),
                ),
              ),
              _buildActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.3,
        color: Color(0xFF0F0F1A),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 20, 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Color(0xFFE65100), Color(0xFFF57C00)],
                  ).createShader(bounds),
                  child: const Text(
                    'Kế Hoạch Được Tạo',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tinh chỉnh lịch trình hẹn hò của bạn',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context, null),
            icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 24),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    final isWithinBudget = widget.plan.budgetInput == null ||
        _totalEstimated <= widget.plan.budgetInput!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC), // Very soft slate white
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSummaryRow(
            'Ngân sách dự kiến',
            widget.plan.budgetDisplay,
            const Color(0xFFE65100),
            isBold: true,
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: const Color(0xFFE2E8F0),
          ),
          const SizedBox(height: 14),
          _buildSummaryRow(
            'Tổng chi phí ước tính',
            _formatMoney(_totalEstimated),
            isWithinBudget ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
            isBold: true,
          ),
          const SizedBox(height: 14),
          _buildSummaryRow(
            'Địa điểm đã chọn',
            '${_selectedIndices.length} / ${widget.plan.places.length}',
            const Color(0xFF1565C0),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, Color valueColor, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF334155),
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildDateTips() {
    if (widget.plan.dateTips == null || widget.plan.dateTips!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFFF3E0),
            const Color(0xFFFFE0B2).withOpacity(0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFB74D).withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: widget.plan.dateTips!.asMap().entries.map((entry) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: entry.key < widget.plan.dateTips!.length - 1 ? 12 : 0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.auto_awesome,
                  size: 16,
                  color: Color(0xFFE65100),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    entry.value,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF3E2723),
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPlacesList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.plan.places.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final placeData = widget.plan.places[index];
        final placeName = placeData is Map ? placeData['name'] : 'Địa điểm #${index + 1}';
        final address = placeData is Map ? placeData['address'] : '';
        final price = placeData is Map ? (placeData['average_price'] ?? placeData['price']) : 0;
        final isSelected = _selectedIndices.contains(index);

        String? imageUrl;
        if (placeData is Map) {
          if (placeData['media'] != null &&
              placeData['media'] is List &&
              (placeData['media'] as List).isNotEmpty) {
            final firstMedia = (placeData['media'] as List).first;
            imageUrl = firstMedia is Map ? firstMedia['url'] : null;
          } else if (placeData['images'] != null &&
              placeData['images'] is List &&
              (placeData['images'] as List).isNotEmpty) {
            final firstImage = (placeData['images'] as List).first;
            imageUrl = firstImage is Map ? firstImage['url'] : firstImage as String?;
          }
        }

        final placeId = placeData is Map ? placeData['id'] : null;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFFDE7) : const Color(0xFFFAFAFA), // Premium yellow-white for checked
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? const Color(0xFFFFB74D) : const Color(0xFFE2E8F0),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFFFFB74D).withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Row(
              children: [
                // Custom circular checked state
                GestureDetector(
                  onTap: () => _togglePlace(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? const Color(0xFFFFB74D) : Colors.transparent,
                        border: Border.all(
                          color: isSelected ? const Color(0xFFFFB74D) : const Color(0xFF94A3B8),
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 14,
                            )
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: placeId != null
                        ? () {
                            context.push('/places/$placeId');
                          }
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 12, 16, 12),
                      child: Row(
                        children: [
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: imageUrl != null
                                    ? Image.network(
                                        imageUrl,
                                        width: 58,
                                        height: 58,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return _buildPlaceholder(index);
                                        },
                                      )
                                    : _buildPlaceholder(index),
                              ),
                              Positioned(
                                top: 2,
                                left: 2,
                                child: Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.9),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFFFFB74D), width: 1),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.location_on,
                                      size: 10,
                                      color: Color(0xFFFFB74D),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  placeName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: isSelected ? const Color(0xFF0F0F1A) : const Color(0xFF64748B),
                                    decoration: isSelected ? null : TextDecoration.lineThrough,
                                    decorationColor: const Color(0xFF94A3B8),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                if (address != null && address.isNotEmpty)
                                  Text(
                                    address,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF64748B),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                const SizedBox(height: 4),
                                if (price != null && price > 0)
                                  Text(
                                    '~${_formatMoney(price)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFFE65100),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _togglePlace(int index) {
    setState(() {
      if (_selectedIndices.contains(index)) {
        if (_selectedIndices.length > 1) {
          _selectedIndices.remove(index);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Kế hoạch phải có ít nhất 1 địa điểm'),
              duration: Duration(seconds: 1),
            ),
          );
        }
      } else {
        _selectedIndices.add(index);
      }
    });
  }

  String _formatMoney(dynamic amount) {
    if (amount == null) return '0';
    final num value = amount is num ? amount : (int.tryParse(amount.toString()) ?? 0);
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).round()}k';
    }
    return value.toString();
  }

  Widget _buildPlaceholder(int index) {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.image_outlined,
        color: Color(0xFFFFB74D),
        size: 24,
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          if (widget.onRegenerate != null)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context, null);
                  widget.onRegenerate?.call();
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  side: const BorderSide(color: Color(0xFFFFB74D), width: 1.5),
                  foregroundColor: const Color(0xFFFFB74D),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(
                  'Tạo lại kế hoạch',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          if (widget.onRegenerate != null) const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context, null),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                  ),
                  child: const Text(
                    'Đóng',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFB74D), Color(0xFFFF8A65)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF8A65).withOpacity(0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      final selectedPlaces = <dynamic>[];
                      for (int idx in _selectedIndices) {
                        selectedPlaces.add(widget.plan.places[idx]);
                      }
                      Navigator.pop(context, selectedPlaces);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Lưu kế hoạch',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
