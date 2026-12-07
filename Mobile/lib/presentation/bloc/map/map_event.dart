import 'package:trove/models/location.dart';

abstract class MapEvent {}

class MapInitialized extends MapEvent {}

class LocationUpdated extends MapEvent {
  final Location location;
  LocationUpdated(this.location);
}

class RouteRequested extends MapEvent {
  final Location start;
  final Location end;
  RouteRequested(this.start, this.end);
}

class NavigationStarted extends MapEvent {
  final Location start;
  final Location end;
  NavigationStarted(this.start, this.end);
}

class DestinationSelected extends MapEvent {
  final Location location;
  DestinationSelected(this.location);
}
