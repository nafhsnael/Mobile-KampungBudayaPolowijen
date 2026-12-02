import 'package:flutter/material.dart';

import '../../domain/entities/article_content.dart';
import '../controller/article_controller.dart';

class ArticleScreen extends StatefulWidget {
  const ArticleScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  static const _brown = Color(0xFF4B291F);
  static const _gold = Color(0xFFC99B45);
  static const _cream = Color(0xFFFFF7EA);

  final _controller = ArticleController();

  @override
  Widget build(BuildContext context) {
    final article = _controller.article;
    if (article == null) {
      return Scaffold(
        backgroundColor: _cream,
        appBar: AppBar(
          title: const Text('Artikel'),
          backgroundColor: _brown,
          foregroundColor: Colors.white,
          leading: IconButton(
            tooltip: 'Kembali ke Home',
            onPressed: widget.onBack,
            icon: const Icon(Icons.home_outlined),
          ),
        ),
        body: const Center(
          child: Text('Belum ada artikel tersedia.'),
        ),
      );
    }
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Container(
              height: 58,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: _brown,
                borderRadius: BorderRadius.circular(32),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x294B291F),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Kembali ke Home',
                      onPressed: widget.onBack,
                      icon: const Icon(Icons.home_outlined, color: _brown),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KAMPUNG BUDAYA',
                          style: TextStyle(
                            color: _gold,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Polowijen',
                          style: TextStyle(
                            color: _gold,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: _gold,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Cari',
                      onPressed: () {},
                      icon: const Icon(Icons.search, color: _brown),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
              children: [
                _buildIntroduction(article),
                _buildHistory(article),
                _buildActivities(article),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroduction(ArticleContent article) {
    return Container(
      decoration: const BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 116,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  article.heroImage,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
                ColoredBox(color: Colors.white.withValues(alpha: 0.34)),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      article.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _brown,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      article.subtitle,
                      style: const TextStyle(
                        color: _brown,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Text(
              article.introduction,
              style: const TextStyle(
                color: _brown,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(ArticleContent article) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      decoration: const BoxDecoration(
        color: _gold,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            article.historyTitle,
            style: const TextStyle(
              color: _brown,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            article.history,
            style: const TextStyle(color: _brown, fontSize: 12, height: 1.35),
          ),
        ],
      ),
    );
  }

  Widget _buildActivities(ArticleContent article) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      decoration: const BoxDecoration(
        color: _brown,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            article.activitiesTitle,
            style: const TextStyle(
              color: _gold,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            article.activities,
            style: const TextStyle(
              color: Color(0xFFFFF1DE),
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}