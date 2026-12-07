import 'package:flutter/material.dart';
import 'package:trove/core/config/themes/app_colors.dart' as ThemeColors;
import 'package:trove/services/mapbox_service.dart';
import 'package:trove/core/services/service_provider.dart';
import 'package:trove/models/search_suggestion.dart';

class SearchSuggestionsScreen extends StatefulWidget {
  final List<SearchSuggestion> suggestions;
  final Function(SearchSuggestion) onSuggestionSelected;

  const SearchSuggestionsScreen({
    Key? key,
    required this.suggestions,
    required this.onSuggestionSelected,
  }) : super(key: key);

  @override
  State<SearchSuggestionsScreen> createState() =>
      _SearchSuggestionsScreenState();
}

class _SearchSuggestionsScreenState extends State<SearchSuggestionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final MapboxService _mapboxService = serviceProvider.mapboxService;
  List<SearchSuggestion> _currentSuggestions = [];

  @override
  void initState() {
    super.initState();
    _currentSuggestions = widget.suggestions;
  }

  Future<void> _searchPlace(String query) async {
    if (query.isEmpty) {
      setState(() {
        _currentSuggestions = [];
      });
      return;
    }

    final suggestions = await _mapboxService.getSearchSuggestions(query);
    setState(() {
      _currentSuggestions = suggestions;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: ThemeColors.blackPrimary,
                ),
                child: TextField(
                  style: TextStyle(color: Colors.grey),
                  controller: _searchController,
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                    prefixIcon: IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.grey,
                        size: 22,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        Icons.search,
                        color: Colors.grey,
                        size: 22,
                      ),
                      onPressed: () => _searchPlace(_searchController.text),
                    ),
                    hintText: 'Search location...',
                    border: InputBorder.none,
                    hintStyle: TextStyle(color: Colors.grey),
                  ),
                  onChanged: _searchPlace,
                ),
              ),
            ),
            // Search result list
            Expanded(
              child: ListView.builder(
                shrinkWrap: true, // Avoid overflow issues
                itemCount: _currentSuggestions.length,
                itemBuilder: (context, index) {
                  final suggestion = _currentSuggestions[index];
                  return ListTile(
                    title: Text(suggestion.placeName),
                    onTap: () => widget.onSuggestionSelected(suggestion),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
