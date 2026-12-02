import '../../data/home_repository.dart';
import '../../domain/entities/article_content.dart';

/// Artikel hanya dibaca (tanpa state yang berubah), jadi bukan ChangeNotifier.
class ArticleController {
  ArticleController({HomeRepository? repository})
      : article = (repository ?? HomeRepository()).getArticle();

  final ArticleContent? article;
}