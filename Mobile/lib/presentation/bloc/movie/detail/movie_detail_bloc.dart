import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:trove/data/response/movie/detail_response.dart';
import 'package:trove/services/movie_service.dart';

part 'movie_detail_event.dart';
part 'movie_detail_state.dart';

class MovieDetailBloc extends Bloc<MovieDetailEvent, MovieDetailState> {
  final MovieService _movieService;

  MovieDetailBloc({required MovieService movieService})
      : _movieService = movieService,
        super(MovieDetailInitial()) {
    on<LoadMovieDetail>(_onLoadMovieDetail);
  }

  Future<void> _onLoadMovieDetail(
    LoadMovieDetail event,
    Emitter<MovieDetailState> emit,
  ) async {
    emit(MovieDetailLoading());
    try {
      final movie = await _movieService.getMovieDetail(event.slug);

      if (movie != null) {
        emit(MovieDetailLoaded(movie: movie));
      } else {
        emit(const MovieDetailError(message: "Không tìm thấy thông tin phim"));
      }
    } catch (e) {
      emit(MovieDetailError(message: "Lỗi tải thông tin: $e"));
    }
  }
}
