// lib/presentation/bloc/announcement/announcements_event.dart
import 'package:equatable/equatable.dart';

abstract class AnnouncementsEvent extends Equatable {
  const AnnouncementsEvent();
  @override
  List<Object?> get props => [];
}

class FetchAnnouncements extends AnnouncementsEvent {}
