import 'package:equatable/equatable.dart';

abstract class PlaceReviewEvent extends Equatable {
  const PlaceReviewEvent();

  @override
  List<Object?> get props => [];
}

class LoadReviewsEvent extends PlaceReviewEvent {
  final int placeId;

  const LoadReviewsEvent({required this.placeId});

  @override
  List<Object?> get props => [placeId];
}

class AddReviewEvent extends PlaceReviewEvent {
  final int placeId;
  final double rating;
  final String comment;

  const AddReviewEvent({
    required this.placeId,
    required this.rating,
    required this.comment,
  });

  @override
  List<Object?> get props => [placeId, rating, comment];
}

class DeleteReviewEvent extends PlaceReviewEvent {
  final int reviewId;

  const DeleteReviewEvent({required this.reviewId});

  @override
  List<Object?> get props => [reviewId];
}

class UpdateRatingEvent extends PlaceReviewEvent {
  final double rating;

  const UpdateRatingEvent({required this.rating});

  @override
  List<Object?> get props => [rating];
}

class UpdateCommentEvent extends PlaceReviewEvent {
  final String comment;

  const UpdateCommentEvent({required this.comment});

  @override
  List<Object?> get props => [comment];
}

class ClearFormEvent extends PlaceReviewEvent {
  const ClearFormEvent();
}

class UpdateReviewEvent extends PlaceReviewEvent {
  final int reviewId;
  final int placeId;
  final double? rating;
  final String? comment;

  const UpdateReviewEvent({
    required this.reviewId,
    required this.placeId,
    this.rating,
    this.comment,
  });

  @override
  List<Object?> get props => [reviewId, placeId, rating, comment];
}
