// lib/presentation/bloc/category/category_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:trove/models/category.dart';
import '../../../services/activity_service.dart';
import 'package:trove/core/utils/error_message_helper.dart';
part 'category_event.dart';
part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CategoryService _categoryService;

  CategoryBloc({required CategoryService categoryService})
      : _categoryService = categoryService,
        super(CategoryInitial()) {
    on<CategoriesRequested>(_onCategoriesRequested);
    on<CategoryCreated>(_onCategoryCreated);
  }

  Future<void> _onCategoriesRequested(
    CategoriesRequested event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      emit(CategoryLoading());
      final categories = await _categoryService.getCategories();
      emit(CategoriesLoaded(categories));
    } catch (e) {
      emit(CategoryError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }

  Future<void> _onCategoryCreated(
    CategoryCreated event,
    Emitter<CategoryState> emit,
  ) async {
    try {
      await _categoryService.createCategory(
        name: event.name,
        displayName: event.displayName,
        description: event.description,
        isActive: event.isActive,
      );
      // Reload categories after creation
      add(CategoriesRequested());
    } catch (e) {
      emit(CategoryError(ErrorMessageHelper.getFriendlyMessage(e)));
    }
  }
}
