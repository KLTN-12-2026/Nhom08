// lib/presentation/bloc/category/category_event.dart
part of 'category_bloc.dart';

sealed class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object> get props => [];
}

class CategoriesRequested extends CategoryEvent {}

class CategoryCreated extends CategoryEvent {
  final String name;
  final String displayName;
  final String? description;
  final bool isActive;

  const CategoryCreated({
    required this.name,
    required this.displayName,
    this.description,
    required this.isActive,
  });

  @override
  List<Object> get props => [name, displayName, description ?? '', isActive];
}
