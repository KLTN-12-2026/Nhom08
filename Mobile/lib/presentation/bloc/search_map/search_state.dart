import 'package:trove/models/search_suggestion.dart';

abstract class SearchState {}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchSuccess extends SearchState {
  final List<SearchSuggestion> suggestions;
  SearchSuccess(this.suggestions);
}

class SearchError extends SearchState {
  final String message;
  SearchError(this.message);
}
