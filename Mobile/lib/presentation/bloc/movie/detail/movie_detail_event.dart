part of 'movie_detail_bloc.dart';

abstract class MovieDetailEvent extends Equatable {
  const MovieDetailEvent();

  @override
  List<Object?> get props => [];
}

class LoadMovieDetail extends MovieDetailEvent {
  final String slug;

  const LoadMovieDetail({required this.slug});

  @override
  List<Object?> get props => [slug];
}
