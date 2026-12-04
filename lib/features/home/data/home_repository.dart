import '../domain/entities/article_content.dart';
import '../domain/entities/explore_category.dart';
import '../domain/entities/home_banner.dart';

class HomeRepository {
  List<HomeBanner> getBanners() => const [];

  ArticleContent? getArticle() => null;

  List<ExploreCategory> getExploreCategories() => const [];
}
