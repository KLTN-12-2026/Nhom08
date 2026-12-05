import 'package:flutter/material.dart';
import 'package:trove/core/config/themes/app_colors.dart';

class PlaceRatingSelector extends StatelessWidget {
  final double rating;
  final ValueChanged<double> onChanged;
  const PlaceRatingSelector(
      {super.key, required this.rating, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: () => onChanged(index + 1.0),
          child: Icon(
            index < rating ? Icons.star : Icons.star_border,
            color: index < rating ? warningColor : textSecondary,
            size: 32,
          ),
        );
      }),
    );
  }
}
