import 'package:flutter/material.dart';

class PlaceEditSubmitButton extends StatelessWidget {
  final bool submitting;
  final VoidCallback onPressed;
  const PlaceEditSubmitButton(
      {super.key, required this.submitting, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: submitting ? null : onPressed,
        child: submitting
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2))
            : const Text('Lưu thay đổi'),
      ),
    );
  }
}
