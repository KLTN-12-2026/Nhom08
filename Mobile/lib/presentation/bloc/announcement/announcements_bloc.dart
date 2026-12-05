// lib/presentation/bloc/announcement/announcements_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../data/repository/announcement_repository.dart';
import 'announcements_event.dart';
import 'announcements_state.dart';

class AnnouncementsBloc extends Bloc<AnnouncementsEvent, AnnouncementsState> {
  final AnnouncementRepository _repository;

  AnnouncementsBloc(this._repository) : super(AnnouncementsInitial()) {
    on<FetchAnnouncements>(_onFetchAnnouncements);
  }

  Future<void> _onFetchAnnouncements(
    FetchAnnouncements event,
    Emitter<AnnouncementsState> emit,
  ) async {
    emit(AnnouncementsLoading());
    try {
      final response = await _repository.fetchAnnouncements();
      emit(AnnouncementsLoaded(response));
    } catch (e) {
      emit(AnnouncementsError(e.toString()));
    }
  }
}
