import '../../../core/services/mobile_api_client.dart';
import '../../../core/utils/session_storage.dart';
import '../domain/entities/visitor_review.dart';

class ReviewSummary {
  const ReviewSummary({
    required this.averageRating,
    required this.reviewCount,
  });

  final double averageRating;
  final int reviewCount;

  factory ReviewSummary.fromJson(Map<String, dynamic> json) {
    final averageRating = double.tryParse(
      json['averageRating']?.toString() ?? '',
    );
    final reviewCount = int.tryParse(json['reviewCount']?.toString() ?? '');
    if (averageRating == null || reviewCount == null) {
      throw StateError('Format ringkasan ulasan dari API tidak sesuai.');
    }
    return ReviewSummary(
      averageRating: averageRating,
      reviewCount: reviewCount,
    );
  }
}

class ReviewPage {
  const ReviewPage({required this.reviews, required this.hasMore});

  final List<VisitorReview> reviews;
  final bool hasMore;
}

class ReviewRepository {
  ReviewRepository({MobileApiClient? apiClient})
      : _apiClient = apiClient ?? MobileApiClient();

  final MobileApiClient _apiClient;
  static const pageSize = 10;

  Future<ReviewSummary> getSummary() async {
    final data = await _apiClient.getData('reviews/summary');
    return ReviewSummary.fromJson(data);
  }

  Future<ReviewPage> getReviews({required int page}) async {
    final response = await _apiClient.getListPage(
      'reviews',
      page: page,
      perPage: pageSize,
    );
    final reviews = response.items.map(VisitorReview.fromJson).toList();
    final hasMore = response.meta['hasMore'] == true;
    return ReviewPage(reviews: reviews, hasMore: hasMore);
  }

  Future<VisitorReview?> getMyReview() async {
    final token = await _requireToken();
    final data = await _apiClient.getData('reviews/me', accessToken: token);
    final review = data['review'];
    if (review == null) return null;
    if (review is! Map) {
      throw const ApiException(
        'Format ulasan Anda dari API tidak sesuai.',
        type: ApiErrorType.invalidResponse,
      );
    }
    return VisitorReview.fromJson(Map<String, dynamic>.from(review));
  }

  Future<VisitorReview> saveReview({
    required int rating,
    required String comment,
    String? reviewId,
  }) async {
    final token = await _requireToken();
    final data = reviewId == null
        ? await _apiClient.postData(
            'reviews',
            body: {'rating': rating, 'comment': comment},
            accessToken: token,
          )
        : await _apiClient.putData(
            'reviews/$reviewId',
            body: {'rating': rating, 'comment': comment},
            accessToken: token,
          );
    return VisitorReview.fromJson(data);
  }

  Future<void> deleteReview(String reviewId) async {
    final token = await _requireToken();
    await _apiClient.deleteResult(
      'reviews/$reviewId',
      accessToken: token,
    );
  }

  Future<bool> isLoggedIn() async =>
      (await SessionStorage.getAccessToken())?.isNotEmpty ?? false;

  Future<String> _requireToken() async {
    final token = await SessionStorage.getAccessToken();
    if (token == null || token.isEmpty) {
      throw StateError('Sesi login tidak ditemukan. Silakan login kembali.');
    }
    return token;
  }
}
