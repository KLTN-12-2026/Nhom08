# PlaceBloc - Simple BLoC Architecture

## 📋 Overview

PlaceBloc quản lý state cho danh sách địa điểm, chi tiết địa điểm và các thao tác yêu thích.

## 🎯 Features

- ✅ Load danh sách địa điểm
- ✅ Filter theo category
- ✅ Search địa điểm
- ✅ Load chi tiết địa điểm
- ✅ Toggle favorite
- ✅ Refresh danh sách
- ✅ Clear search

## 📦 Events

### `PlacesRequested`

```dart
// Load tất cả địa điểm
context.read<PlaceBloc>().add(const PlacesRequested());

// Load với filter category
context.read<PlaceBloc>().add(const PlacesRequested(category: 'restaurant'));

// Load với search
context.read<PlaceBloc>().add(const PlacesRequested(search: 'pizza'));

// Load với pagination
context.read<PlaceBloc>().add(const PlacesRequested(page: 2, perPage: 10));
```

### `PlaceDetailRequested`

```dart
// Load chi tiết địa điểm
context.read<PlaceBloc>().add(PlaceDetailRequested('place_id_123'));
```

### `PlaceFavoriteToggled`

```dart
// Toggle favorite
context.read<PlaceBloc>().add(PlaceFavoriteToggled(123));
```

### `PlacesRefreshed`

```dart
// Refresh danh sách
context.read<PlaceBloc>().add(const PlacesRefreshed());
```

### `PlaceSearchCleared`

```dart
// Clear search
context.read<PlaceBloc>().add(const PlaceSearchCleared());
```

## 📊 States

### `PlaceInitial`

- State ban đầu khi BLoC được tạo

### `PlaceLoading`

- Đang load dữ liệu

### `PlacesLoaded`

```dart
class PlacesLoaded {
  final List<Place> places;
  final String? searchQuery;
  final String? categoryFilter;
}
```

### `PlaceDetailLoaded`

```dart
class PlaceDetailLoaded {
  final Place place;
}
```

### `PlaceError`

```dart
class PlaceError {
  final String message;
}
```

### `PlaceEmpty`

```dart
class PlaceEmpty {
  final String message; // Default: 'No places found'
}
```

## 🔧 Usage Example

### 1. Setup BLoC Provider

```dart
BlocProvider(
  create: (context) => blocFactory.createPlaceBloc(),
  child: PlacesScreen(),
)
```

### 2. Listen to States

```dart
BlocConsumer<PlaceBloc, PlaceState>(
  listener: (context, state) {
    if (state is PlaceError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message)),
      );
    }
  },
  builder: (context, state) {
    if (state is PlaceLoading) {
      return CircularProgressIndicator();
    }

    if (state is PlaceError) {
      return ErrorWidget(state.message);
    }

    if (state is PlaceEmpty) {
      return EmptyWidget(state.message);
    }

    if (state is PlacesLoaded) {
      return PlacesList(places: state.places);
    }

    return SizedBox.shrink();
  },
)
```

### 3. Trigger Events

```dart
// Load places on init
@override
void initState() {
  super.initState();
  context.read<PlaceBloc>().add(const PlacesRequested());
}

// Search places
void _onSearchChanged(String query) {
  context.read<PlaceBloc>().add(PlacesRequested(search: query));
}

// Filter by category
void _onCategorySelected(String category) {
  context.read<PlaceBloc>().add(PlacesRequested(category: category));
}

// Toggle favorite
void _onFavoriteToggled(int placeId) {
  context.read<PlaceBloc>().add(PlaceFavoriteToggled(placeId));
}
```

## 🎨 UI Integration

### Search Bar

```dart
TextField(
  onChanged: (query) {
    context.read<PlaceBloc>().add(PlacesRequested(search: query));
  },
  decoration: InputDecoration(
    hintText: 'Search places...',
    suffixIcon: IconButton(
      icon: Icon(Icons.clear),
      onPressed: () {
        context.read<PlaceBloc>().add(const PlaceSearchCleared());
      },
    ),
  ),
)
```

### Category Filter

```dart
DropdownButton<String>(
  value: selectedCategory,
  onChanged: (category) {
    context.read<PlaceBloc>().add(PlacesRequested(category: category));
  },
  items: categories.map((category) {
    return DropdownMenuItem(
      value: category.name,
      child: Text(category.displayName),
    );
  }).toList(),
)
```

### Places List

```dart
ListView.builder(
  itemCount: state.places.length,
  itemBuilder: (context, index) {
    final place = state.places[index];
    return PlaceCard(
      place: place,
      onFavoriteToggled: () {
        context.read<PlaceBloc>().add(PlaceFavoriteToggled(place.id));
      },
    );
  },
)
```

## 🔄 State Flow

```
PlaceInitial
    ↓
PlaceLoading (when PlacesRequested)
    ↓
PlacesLoaded | PlaceEmpty | PlaceError
    ↓
PlaceLoading (when PlaceDetailRequested)
    ↓
PlaceDetailLoaded | PlaceError
```

## 🎯 Best Practices

1. **Always handle all states** - Loading, Error, Empty, Loaded
2. **Use BlocConsumer** for both UI updates and side effects
3. **Debounce search** to avoid too many API calls
4. **Show loading indicators** during async operations
5. **Handle errors gracefully** with user-friendly messages
6. **Use refresh indicators** for pull-to-refresh functionality
