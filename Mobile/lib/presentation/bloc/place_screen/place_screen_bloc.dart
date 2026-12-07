// lib/presentation/bloc/place_screen/place_screen_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

// Events
abstract class PlaceScreenEvent extends Equatable {
  const PlaceScreenEvent();
  @override
  List<Object?> get props => [];
}

class ToggleAnnouncementEvent extends PlaceScreenEvent {
  final bool show;
  const ToggleAnnouncementEvent(this.show);
  @override
  List<Object?> get props => [show];
}

class UpdateScrollOffsetEvent extends PlaceScreenEvent {
  final double offset;
  const UpdateScrollOffsetEvent(this.offset);
  @override
  List<Object?> get props => [offset];
}

// State
class PlaceScreenState extends Equatable {
  final bool showAnnouncement;
  final bool isNavBarVisible;
  final double lastScrollOffset;

  const PlaceScreenState({
    required this.showAnnouncement,
    required this.isNavBarVisible,
    required this.lastScrollOffset,
  });

  PlaceScreenState copyWith({
    bool? showAnnouncement,
    bool? isNavBarVisible,
    double? lastScrollOffset,
  }) {
    return PlaceScreenState(
      showAnnouncement: showAnnouncement ?? this.showAnnouncement,
      isNavBarVisible: isNavBarVisible ?? this.isNavBarVisible,
      lastScrollOffset: lastScrollOffset ?? this.lastScrollOffset,
    );
  }

  @override
  List<Object?> get props =>
      [showAnnouncement, isNavBarVisible, lastScrollOffset];
}

// Bloc
class PlaceScreenBloc extends Bloc<PlaceScreenEvent, PlaceScreenState> {
  PlaceScreenBloc()
      : super(const PlaceScreenState(
          showAnnouncement: true,
          isNavBarVisible: true,
          lastScrollOffset: 0,
        )) {
    on<ToggleAnnouncementEvent>((event, emit) {
      emit(state.copyWith(showAnnouncement: event.show));
    });
    on<UpdateScrollOffsetEvent>((event, emit) {
      // Determine visibility based on scroll direction
      bool shouldShow =
          event.offset <= state.lastScrollOffset || event.offset < 0;
      emit(state.copyWith(
        isNavBarVisible: shouldShow,
        lastScrollOffset: event.offset,
      ));
    });
  }
}
