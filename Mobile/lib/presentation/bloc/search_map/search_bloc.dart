import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:trove/services/mapbox_service.dart';
import 'package:trove/presentation/bloc/search_map/search_event.dart';
import 'package:trove/presentation/bloc/search_map/search_state.dart';

class SearchMapBloc extends Bloc<SearchEvent, SearchState> {
  final MapboxService _mapboxService;

  SearchMapBloc({required MapboxService mapboxService})
      : _mapboxService = mapboxService,
        super(SearchInitial()) {
    on<SearchQueryChanged>(_onSearchQueryChanged);
    on<SearchSuggestionSelected>(_onSearchSuggestionSelected);
  }

  Future<void> _onSearchQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query.isEmpty) {
      emit(SearchSuccess([]));
      return;
    }

    emit(SearchLoading());
    try {
      final suggestions =
          await _mapboxService.getSearchSuggestions(event.query);
      emit(SearchSuccess(suggestions));
    } catch (e) {
      emit(SearchError('Failed to get suggestions: ${e.toString()}'));
    }
  }

  void _onSearchSuggestionSelected(
    SearchSuggestionSelected event,
    Emitter<SearchState> emit,
  ) {
    // Handle suggestion selection if needed
  }
}
