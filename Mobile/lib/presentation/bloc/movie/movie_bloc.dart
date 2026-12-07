// lib/presentation/bloc/movie/movie_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../services/movie_service.dart';
import '../../../data/response/movie/movie_model.dart';

part 'movie_event.dart';
part 'movie_state.dart';

class MovieBloc extends Bloc<MovieEvent, MovieState> {
  final MovieService _movieService;

  MovieBloc({
    required MovieService movieService,
  })  : _movieService = movieService,
        super(MovieInitial()) {
    on<MoviesRequested>(_onMoviesRequested);
    on<MoviesRefreshed>(_onMoviesRefreshed);
  }

  Future<void> _onMoviesRequested(
    MoviesRequested event,
    Emitter<MovieState> emit,
  ) async {
    emit(MovieLoading());
    try {
      final movies = await _movieService.getMovies();

      if (movies.isEmpty) {
        emit(MovieEmpty(message: 'Không có phim nào'));
      } else {
        emit(MoviesLoaded(movies: movies));
      }
    } catch (e) {
      emit(MovieError(message: 'Không thể tải danh sách phim: $e'));
    }
  }

  Future<void> _onMoviesRefreshed(
    MoviesRefreshed event,
    Emitter<MovieState> emit,
  ) async {
    add(MoviesRequested());
  }
}
