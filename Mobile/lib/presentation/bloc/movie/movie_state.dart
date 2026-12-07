// lib/presentation/bloc/movie/movie_state.dart
part of 'movie_bloc.dart';

sealed class MovieState extends Equatable {
  const MovieState();

  @override
  List<Object> get props => [];
}

final class MovieInitial extends MovieState {}

class MovieLoading extends MovieState {}

class MoviesLoaded extends MovieState {
  final List<MovieModel> movies;

  const MoviesLoaded({required this.movies});

  @override
  List<Object> get props => [movies];
}

class MovieError extends MovieState {
  final String message;
  const MovieError({required this.message});

  @override
  List<Object> get props => [message];
}

class MovieEmpty extends MovieState {
  final String message;
  const MovieEmpty({this.message = 'Không có phim nào'});

  @override
  List<Object> get props => [message];
}
