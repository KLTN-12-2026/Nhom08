import 'package:flutter/material.dart';
import '../../../../core/config/themes/app_colors.dart';

enum PriceRange {
  low, // Dưới 200k
  medium, // 200k - 500k
  high, // Trên 500k
}

class PriceWidget extends StatelessWidget {
  final PriceRange? selectedPrice;
  final Function(PriceRange?) onPriceSelected;

  const PriceWidget({
    Key? key,
    this.selectedPrice,
    required this.onPriceSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildPriceButton(
              'Dưới 200k',
              PriceRange.low,
              Icons.attach_money,
            ),
            const SizedBox(width: 8),
            _buildPriceButton(
              '200k - 500k',
              PriceRange.medium,
              Icons.monetization_on,
            ),
            const SizedBox(width: 8),
            _buildPriceButton(
              'Trên 500k',
              PriceRange.high,
              Icons.diamond,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceButton(String text, PriceRange priceRange, IconData icon) {
    final isSelected = selectedPrice == priceRange;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          // Toggle selection: if already selected, deselect it
          onPriceSelected(isSelected ? null : priceRange);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? primaryColor : borderSecondary,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? textColor : textSecondary,
              ),
              const SizedBox(height: 4),
              Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? textColor : textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
