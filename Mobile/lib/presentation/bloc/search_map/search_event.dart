import 'package:trove/models/search_suggestion.dart';

abstract class SearchEvent {}

class SearchQueryChanged extends SearchEvent {
  final String query;
  SearchQueryChanged(this.query);
}

class SearchSuggestionSelected extends SearchEvent {
  final SearchSuggestion suggestion;
  SearchSuggestionSelected(this.suggestion);
}
