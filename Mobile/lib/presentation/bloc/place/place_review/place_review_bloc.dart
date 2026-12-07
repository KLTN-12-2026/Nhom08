import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trove/models/review.dart';
import 'package:trove/services/review_service.dart';
import 'place_review_event.dart';
import 'place_review_state.dart';

class PlaceReviewBloc extends Bloc<PlaceReviewEvent, PlaceReviewState> {
  final ReviewService _reviewService;

  PlaceReviewBloc({
    required ReviewService reviewService,
  })  : _reviewService = reviewService,
        super(PlaceReviewInitial()) {
    on<LoadReviewsEvent>(_onLoadReviews);
    on<AddReviewEvent>(_onAddReview);
    on<UpdateReviewEvent>(_onUpdateReview);
    on<DeleteReviewEvent>(_onDeleteReview);
    on<UpdateRatingEvent>(_onUpdateRating);
    on<UpdateCommentEvent>(_onUpdateComment);
    on<ClearFormEvent>(_onClearForm);
  }

  Future<void> _onLoadReviews(
    LoadReviewsEvent event,
    Emitter<PlaceReviewState> emit,
  ) async {
    final currentState = state;
    final selectedRating = currentState is PlaceReviewLoaded
        ? currentState.selectedRating
        : currentState is PlaceReviewLoading
            ? currentState.selectedRating
            : 0.0;
    final comment = currentState is PlaceReviewLoaded
        ? currentState.comment
        : currentState is PlaceReviewLoading
            ? currentState.comment
            : '';

    emit(PlaceReviewLoading(
      selectedRating: selectedRating,
      comment: comment,
    ));

    try {
      final response =
          await _reviewService.getPlaceReviews(placeId: event.placeId);

      // Convert ReviewResponse to ReviewModel
      final reviews = response.reviews.map((reviewResponse) {
        // Extract user info
        String userName = 'Người dùng';
        int? userId;
        String? userAvatar;

        if (reviewResponse.user != null) {
          userId = reviewResponse.user!.id;
          final displayName = reviewResponse.user!.displayName;
          final username = reviewResponse.user!.username;
          if (displayName.isNotEmpty) {
            userName = displayName;
          } else if (username.isNotEmpty) {
            userName = username;
          }
          userAvatar = reviewResponse.user!.avatar;
        }

        // Create ReviewModel from ReviewResponse
        return ReviewModel(
          id: reviewResponse.id.toString(),
          placeId: reviewResponse.placeId,
          userId: userId,
          userName: userName,
          userAvatar: userAvatar,
          rating: reviewResponse.rating.toInt(),
          comment: reviewResponse.comment,
          media: [], // ReviewResponse doesn't have media field
          createdAt: reviewResponse.createdAt != null
              ? DateTime.parse(reviewResponse.createdAt!)
              : DateTime.now(),
          updatedAt: reviewResponse.updatedAt != null
              ? DateTime.parse(reviewResponse.updatedAt!)
              : DateTime.now(),
        );
      }).toList();

      // Calculate average rating from reviews if not provided in response
      final averageRating = response.averageRating ??
          (reviews.isNotEmpty
              ? reviews.map((r) => r.rating).reduce((a, b) => a + b) /
                  reviews.length
              : 0.0);

      emit(PlaceReviewLoaded(
        reviews: reviews,
        averageRating: averageRating,
        selectedRating: selectedRating,
        comment: comment,
        placeId: event.placeId,
      ));
    } catch (e) {
      emit(PlaceReviewError(message: 'Không thể tải đánh giá: $e'));
    }
  }

  Future<void> _onAddReview(
    AddReviewEvent event,
    Emitter<PlaceReviewState> emit,
  ) async {
    final currentState = state;
    if (currentState is PlaceReviewLoaded) {
      emit(PlaceReviewAdding());
    }

    try {
      await _reviewService.createReview(
        placeId: event.placeId,
        rating: event.rating,
        comment: event.comment.isNotEmpty ? event.comment : '',
      );

      // Reload reviews to include the new one and clear form
      add(LoadReviewsEvent(placeId: event.placeId));
      add(const ClearFormEvent());

      emit(PlaceReviewSuccess(message: 'Đánh giá đã được thêm thành công!'));
    } catch (e) {
      emit(PlaceReviewError(message: 'Không thể thêm đánh giá: $e'));
    }
  }

  void _onUpdateRating(
    UpdateRatingEvent event,
    Emitter<PlaceReviewState> emit,
  ) {
    final currentState = state;
    if (currentState is PlaceReviewLoaded) {
      emit(currentState.copyWith(selectedRating: event.rating));
    } else if (currentState is PlaceReviewLoading) {
      emit(PlaceReviewLoading(
        selectedRating: event.rating,
        comment: currentState.comment,
      ));
    }
  }

  void _onUpdateComment(
    UpdateCommentEvent event,
    Emitter<PlaceReviewState> emit,
  ) {
    final currentState = state;
    if (currentState is PlaceReviewLoaded) {
      emit(currentState.copyWith(comment: event.comment));
    } else if (currentState is PlaceReviewLoading) {
      emit(PlaceReviewLoading(
        selectedRating: currentState.selectedRating,
        comment: event.comment,
      ));
    }
  }

  void _onClearForm(
    ClearFormEvent event,
    Emitter<PlaceReviewState> emit,
  ) {
    final currentState = state;
    if (currentState is PlaceReviewLoaded) {
      emit(currentState.copyWith(selectedRating: 0.0, comment: ''));
    } else if (currentState is PlaceReviewLoading) {
      emit(PlaceReviewLoading(selectedRating: 0.0, comment: ''));
    }
  }

  Future<void> _onUpdateReview(
    UpdateReviewEvent event,
    Emitter<PlaceReviewState> emit,
  ) async {
    final currentState = state;
    if (currentState is PlaceReviewLoaded) {
      emit(PlaceReviewAdding());
    }

    try {
      await _reviewService.updateReview(
        reviewId: event.reviewId,
        rating: event.rating,
        comment: event.comment,
      );

      // Reload reviews to reflect the update
      add(LoadReviewsEvent(placeId: event.placeId));

      emit(PlaceReviewSuccess(message: 'Đánh giá đã được cập nhật!'));
    } catch (e) {
      emit(PlaceReviewError(message: 'Không thể cập nhật đánh giá: $e'));
    }
  }

  Future<void> _onDeleteReview(
    DeleteReviewEvent event,
    Emitter<PlaceReviewState> emit,
  ) async {
    final currentState = state;
    int? placeId;

    if (currentState is PlaceReviewLoaded) {
      placeId = currentState.placeId;
      emit(PlaceReviewDeleting());
    }

    try {
      await _reviewService.deleteReview(event.reviewId);

      // Reload reviews to reflect the deletion
      if (placeId != null) {
        add(LoadReviewsEvent(placeId: placeId));
      }

      emit(PlaceReviewSuccess(message: 'Đánh giá đã được xóa!'));
    } catch (e) {
      emit(PlaceReviewError(message: 'Không thể xóa đánh giá: $e'));
    }
  }
}
