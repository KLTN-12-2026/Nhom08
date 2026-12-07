// lib/presentation/bloc/movie/movie_event.dart
part of 'movie_bloc.dart';

sealed class MovieEvent extends Equatable {
  const MovieEvent();

  @override
  List<Object> get props => [];
}

class MoviesRequested extends MovieEvent {
  const MoviesRequested();
}

class MoviesRefreshed extends MovieEvent {
  const MoviesRefreshed();
}
