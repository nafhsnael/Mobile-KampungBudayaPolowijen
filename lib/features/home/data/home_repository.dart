import '../domain/entities/article_content.dart';
import '../domain/entities/explore_category.dart';
import '../domain/entities/home_banner.dart';
import '../domain/entities/visitor_review.dart';

class HomeRepository {
  List<HomeBanner> getBanners() => const [];

  List<VisitorReview> getReviews() => const [];

  ArticleContent? getArticle() => null;

  List<ExploreCategory> getExploreCategories() => const [];
}
