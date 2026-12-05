import 'package:flutter/material.dart';

class PlaceNameField extends StatelessWidget {
  final TextEditingController controller;
  const PlaceNameField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(
        labelText: 'Tên địa điểm *',
        border: OutlineInputBorder(),
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Vui lòng nhập tên địa điểm';
        if (v.trim().length < 3) return 'Tên địa điểm phải có ít nhất 3 ký tự';
        return null;
      },
    );
  }
}

class PlaceDescriptionField extends StatelessWidget {
  final TextEditingController controller;
  const PlaceDescriptionField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Mô tả (không bắt buộc)',
        border: OutlineInputBorder(),
      ),
      validator: (v) {
        if (v != null && v.trim().isNotEmpty && v.trim().length < 10) {
          return 'Mô tả phải có ít nhất 10 ký tự nếu có';
        }
        return null;
      },
    );
  }
}

class PlaceAddressField extends StatelessWidget {
  final TextEditingController controller;
  const PlaceAddressField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(
        labelText: 'Địa chỉ *',
        border: OutlineInputBorder(),
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Vui lòng nhập địa chỉ';
        if (v.trim().length < 5) return 'Địa chỉ phải có ít nhất 5 ký tự';
        return null;
      },
    );
  }
}
