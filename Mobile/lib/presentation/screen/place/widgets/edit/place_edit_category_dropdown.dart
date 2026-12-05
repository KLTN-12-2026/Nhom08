// DEPRECATED: PlaceCategoryDropdown is no longer used
// Categories have been replaced with Activity Groups
// This file is kept for reference but should not be used

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:trove/presentation/bloc/place/place_edit/place_edit_bloc.dart';
//
// class PlaceCategoryDropdown extends StatelessWidget {
//   final String? selectedCategory;
//   final List categories; // expects List<Category>
//   const PlaceCategoryDropdown(
//       {super.key, required this.selectedCategory, required this.categories});
//
//   @override
//   Widget build(BuildContext context) {
//     return DropdownButtonFormField<String>(
//       value: selectedCategory,
//       items: categories
//           .map<DropdownMenuItem<String>>((c) => DropdownMenuItem<String>(
//                 value: c.name,
//                 child: Text(c.displayName),
//               ))
//           .toList(),
//       onChanged: (value) {
//         if (value != null) {
//           context.read<PlaceEditBloc>().add(PlaceEditCategoryChanged(value));
//         }
//       },
//       decoration: const InputDecoration(
//         labelText: 'Danh mục *',
//         border: OutlineInputBorder(),
//       ),
//       validator: (v) =>
//           (v == null || v.isEmpty) ? 'Vui lòng chọn danh mục' : null,
//     );
//   }
// }
