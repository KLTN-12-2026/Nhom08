import 'package:equatable/equatable.dart';
import 'package:trove/models/review.dart';

abstract class PlaceReviewState extends Equatable {
  const PlaceReviewState();

  @override
  List<Object?> get props => [];
}

class PlaceReviewInitial extends PlaceReviewState {}

class PlaceReviewLoading extends PlaceReviewState {
  final double selectedRating;
  final String comment;

  const PlaceReviewLoading({
    this.selectedRating = 0.0,
    this.comment = '',
  });

  @override
  List<Object?> get props => [selectedRating, comment];
}

class PlaceReviewLoaded extends PlaceReviewState {
  final List<ReviewModel> reviews;
  final double averageRating;
  final double selectedRating;
  final String comment;
  final int placeId;

  const PlaceReviewLoaded({
    required this.reviews,
    required this.averageRating,
    this.selectedRating = 0.0,
    this.comment = '',
    required this.placeId,
  });

  PlaceReviewLoaded copyWith({
    List<ReviewModel>? reviews,
    double? averageRating,
    double? selectedRating,
    String? comment,
    int? placeId,
  }) {
    return PlaceReviewLoaded(
      reviews: reviews ?? this.reviews,
      averageRating: averageRating ?? this.averageRating,
      selectedRating: selectedRating ?? this.selectedRating,
      comment: comment ?? this.comment,
      placeId: placeId ?? this.placeId,
    );
  }

  @override
  List<Object?> get props =>
      [reviews, averageRating, selectedRating, comment, placeId];
}

class PlaceReviewError extends PlaceReviewState {
  final String message;

  const PlaceReviewError({required this.message});

  @override
  List<Object?> get props => [message];
}

class PlaceReviewSuccess extends PlaceReviewState {
  final String message;

  const PlaceReviewSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

class PlaceReviewAdding extends PlaceReviewState {}

class PlaceReviewDeleting extends PlaceReviewState {}
