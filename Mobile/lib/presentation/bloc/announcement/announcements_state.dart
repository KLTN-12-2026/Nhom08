// lib/presentation/bloc/announcement/announcements_state.dart
import 'package:equatable/equatable.dart';
import 'package:trove/data/response/announcement/announcements_response.dart';

abstract class AnnouncementsState extends Equatable {
  const AnnouncementsState();
  @override
  List<Object?> get props => [];
}

class AnnouncementsInitial extends AnnouncementsState {}

class AnnouncementsLoading extends AnnouncementsState {}

class AnnouncementsLoaded extends AnnouncementsState {
  final AnnouncementsResponse response;
  const AnnouncementsLoaded(this.response);
  @override
  List<Object?> get props => [response];
}

class AnnouncementsError extends AnnouncementsState {
  final String message;
  const AnnouncementsError(this.message);
  @override
  List<Object?> get props => [message];
}
