import 'package:flutter/foundation.dart';

import '../../../../core/services/mobile_api_client.dart';
import '../../data/review_repository.dart';
import '../../domain/entities/visitor_review.dart';

class ReviewActionResult {
  const ReviewActionResult(this.message, {this.success = false});

  final String message;
  final bool success;
}

class ReviewController extends ChangeNotifier {
  ReviewController({ReviewRepository? repository})
      : _repository = repository ?? ReviewRepository();

  final ReviewRepository _repository;
  bool _disposed = false;

  bool isLoading = true;
  bool isLoadingMore = false;
  bool isSubmitting = false;
  bool isDeleting = false;
  bool isLoggedIn = false;
  bool hasMore = false;
  String? error;
  String? loadMoreError;
  String? accountError;
  int _nextPage = 2;
  ReviewSummary summary = const ReviewSummary(averageRating: 0, reviewCount: 0);
  List<VisitorReview> reviews = [];
  VisitorReview? myReview;

  Future<void> load() async {
    isLoading = true;
    error = null;
    loadMoreError = null;
    accountError = null;
    _notify();
    try {
      final loggedIn = await _repository.isLoggedIn();
      summary = await _repository.getSummary();
      final firstPage = await _repository.getReviews(page: 1);
      reviews = firstPage.reviews;
      hasMore = firstPage.hasMore;
      _nextPage = 2;
      isLoggedIn = loggedIn;
      myReview = null;

      if (loggedIn) {
        try {
          myReview = await _repository.getMyReview();
        } on ApiException catch (exception) {
          if (exception.type == ApiErrorType.unauthorized) {
            isLoggedIn = false;
          } else {
            accountError = exception.message;
          }
        } on StateError catch (exception) {
          accountError = exception.message.toString();
        }
      }
    } on ApiException catch (exception) {
      error = exception.message;
    } on StateError catch (exception) {
      error = exception.message.toString();
    } finally {
      isLoading = false;
      _notify();
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore) return;
    isLoadingMore = true;
    loadMoreError = null;
    _notify();
    try {
      final page = await _repository.getReviews(page: _nextPage);
      reviews = [...reviews, ...page.reviews];
      hasMore = page.hasMore;
      _nextPage++;
    } on ApiException catch (exception) {
      loadMoreError = exception.message;
    } on StateError catch (exception) {
      loadMoreError = exception.message.toString();
    } finally {
      isLoadingMore = false;
      _notify();
    }
  }

  Future<ReviewActionResult> saveReview({
    required int rating,
    required String comment,
  }) async {
    if (isSubmitting) {
      return const ReviewActionResult('Ulasan sedang dikirim.');
    }
    if (comment.trim().isEmpty) {
      return const ReviewActionResult('Komentar ulasan wajib diisi.');
    }

    isSubmitting = true;
    _notify();
    try {
      myReview = await _repository.saveReview(
        rating: rating,
        comment: comment.trim(),
        reviewId: myReview?.id,
      );
      await load();
      return const ReviewActionResult('Ulasan berhasil disimpan.', success: true);
    } on ApiException catch (exception) {
      return ReviewActionResult(exception.message);
    } on StateError catch (exception) {
      return ReviewActionResult(exception.message.toString());
    } finally {
      isSubmitting = false;
      _notify();
    }
  }

  Future<ReviewActionResult> deleteMyReview() async {
    final review = myReview;
    if (review == null) {
      return const ReviewActionResult('Ulasan Anda tidak ditemukan.');
    }
    if (isDeleting) {
      return const ReviewActionResult('Ulasan sedang dihapus.');
    }

    isDeleting = true;
    _notify();
    try {
      await _repository.deleteReview(review.id);
      myReview = null;
      await load();
      return const ReviewActionResult('Ulasan berhasil dihapus.', success: true);
    } on ApiException catch (exception) {
      return ReviewActionResult(exception.message);
    } on StateError catch (exception) {
      return ReviewActionResult(exception.message.toString());
    } finally {
      isDeleting = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
