import 'package:flutter/material.dart';

import '../../../event/data/event_repository.dart';
import '../../domain/entities/visitor_review.dart';
import '../controller/home_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    this.userName,
    this.onNavigateToTab,
    this.onOpenArticle,
    this.onOpenExplore,
    this.onOpenEvent,
    this.eventRepository,
    super.key,
  });

  final String? userName;
  final ValueChanged<int>? onNavigateToTab;
  final VoidCallback? onOpenArticle;
  final VoidCallback? onOpenExplore;
  final ValueChanged<String>? onOpenEvent;
  final EventRepository? eventRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _brown = Color(0xFF4B291F);
  static const _gold = Color(0xFFC99B45);
  static const _cream = Color(0xFFFFF7EA);
  static const _terracotta = Color(0xFFA44132);

  late final HomeController _controller = HomeController(
    eventRepository: widget.eventRepository,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToTab(int index) => widget.onNavigateToTab?.call(index);

  void _showSearch() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cari di Polowijen'),
        content: TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Contoh: tari, UMKM, paket',
            prefixIcon: Icon(Icons.search),
          ),
          onSubmitted: (query) {
            Navigator.pop(dialogContext);
            _searchDestination(query);
          },
        ),
      ),
    );
  }

  void _searchDestination(String query) {
    final tab = _controller.searchDestinationTab(query);
    if (tab != null) {
      _navigateToTab(tab);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Coba cari event, UMKM, atau paket.')),
      );
    }
  }

  Future<void> _showRatingDialog() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('API ulasan belum tersedia.')),
    );
  }

  void _showReviews() {
    final reviews = _controller.reviews;
    final averageRating = _controller.averageRating;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final availableHeight = MediaQuery.sizeOf(dialogContext).height * 0.8;

        return Dialog(
          backgroundColor: _cream,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 620,
              maxHeight: availableHeight,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 18, 14, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'SUARA PENGUNJUNG',
                                style: TextStyle(
                                  color: _terracotta,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.8,
                                ),
                              ),
                              const SizedBox(height: 7),
                              const Text(
                                'Ulasan pengunjung',
                                style: TextStyle(
                                  color: Color(0xFF302F2B),
                                  fontSize: 23,
                                  fontWeight: FontWeight.w700,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${averageRating.toStringAsFixed(1)} / 5 '
                                'dari ${reviews.length} ulasan',
                                style: const TextStyle(
                                  color: _brown,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Tutup',
                          onPressed: () => Navigator.pop(dialogContext),
                          icon: const Icon(Icons.close, size: 20),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE8DDD0)),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: reviews.isEmpty
                        ? const Text(
                            'Belum ada ulasan pengunjung.',
                            style: TextStyle(color: _brown),
                          )
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              final columnCount =
                                  constraints.maxWidth > 500 ? 2 : 1;
                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: reviews.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columnCount,
                                  mainAxisExtent: 132,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                                itemBuilder: (context, index) =>
                                    _buildVisitorReviewCard(reviews[index]),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVisitorReviewCard(VisitorReview review) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE8DDD0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF302F2B),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  review.rating,
                  (_) => const Icon(Icons.star, color: _gold, size: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            review.formattedDate,
            style: const TextStyle(color: _brown, fontSize: 9),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Text(
              review.comment,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => _buildScaffold(),
    );
  }

  Widget _buildScaffold() {
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            _buildHeader(),
            const SizedBox(height: 14),
            _buildBanner(),
            const SizedBox(height: 16),
            _buildReviewPanel(),
            const SizedBox(height: 14),
            Text(
              'Kegiatan terdekat',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: _brown,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
            ),
            const SizedBox(height: 6),
            InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () {
                final event = _controller.nearestEvent;
                if (event == null) {
                  _navigateToTab(3);
                } else {
                  widget.onOpenEvent?.call(event.name);
                }
              },
              child: _buildEventCard(),
            ),
            const SizedBox(height: 22),
            Text(
              'Jelajahi Polowijen',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: _brown,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),
            _buildArticleCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 62,
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: _brown,
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1F4B291F), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Beranda',
              onPressed: () => _navigateToTab(0),
              icon: const Icon(Icons.home_outlined, color: _brown, size: 20),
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
                    height: 1.2,
                  ),
                ),
                Text(
                  'Polowijen',
                  style: TextStyle(
                    color: _gold,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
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
              onPressed: _showSearch,
              icon: const Icon(Icons.search, color: _brown, size: 21),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    final banners = _controller.banners;
    final bannerIndex = _controller.bannerIndex;
    if (banners.isEmpty) {
      return Container(
        height: 176,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _brown,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Text(
          'Belum ada cerita tersedia.',
          style: TextStyle(color: _cream),
        ),
      );
    }

    return SizedBox(
      height: 176,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              itemCount: banners.length,
              onPageChanged: _controller.setBannerIndex,
              itemBuilder: (context, index) => Image.asset(
                banners[index].image,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: _brown,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.theater_comedy,
                    color: _gold,
                    size: 54,
                  ),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0x99000000)],
                ),
              ),
            ),
            Positioned(
              left: 10,
              bottom: 10,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _brown,
                  foregroundColor: _gold,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  minimumSize: const Size(0, 40),
                ),
                onPressed: widget.onOpenExplore ?? () => _navigateToTab(3),
                child: Text(banners[bannerIndex].label),
              ),
            ),
            Positioned(
              right: 14,
              bottom: 22,
              child: Row(
                children: List.generate(
                  banners.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(left: 5),
                    width: index == bannerIndex ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: index == bannerIndex ? _gold : Colors.white70,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewPanel() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _brown,
        borderRadius: BorderRadius.circular(19),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1F4B291F), blurRadius: 12, offset: Offset(0, 5)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration:
                const BoxDecoration(color: _gold, shape: BoxShape.circle),
            child: const Icon(Icons.star, color: _brown, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'S U A R A  P E N G U N J U',
                  style: TextStyle(
                    color: _gold,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Bagaimana pengalamanmu?',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Ceritakan kesanmu tentang Kampung Budaya Polowijen.',
                  style: TextStyle(color: Color(0xFFE0D1C9), fontSize: 9),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _gold,
                        foregroundColor: _brown,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        minimumSize: const Size(0, 34),
                        textStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: _showRatingDialog,
                      icon: const Icon(Icons.arrow_forward, size: 14),
                      label: const Text('Beri rating'),
                      iconAlignment: IconAlignment.end,
                    ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        minimumSize: const Size(0, 34),
                        textStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: _showReviews,
                      child: const Text('Lihat Ulasan'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard() {
    final event = _controller.nearestEvent;
    if (_controller.isEventLoading) {
      return const SizedBox(
        height: 142,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (event == null) {
      return Container(
        height: 142,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _brown,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          _controller.eventError == null
              ? 'Belum ada kegiatan terdekat.'
              : _controller.eventError!,
          style: const TextStyle(color: _cream),
          textAlign: TextAlign.center,
        ),
      );
    }

    return Container(
      height: 142,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _brown,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1F4B291F), blurRadius: 12, offset: Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: SizedBox(
              width: 116,
              height: double.infinity,
              child: event.imagePath.startsWith('http')
                  ? Image.network(
                      event.imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.event_outlined,
                        color: _gold,
                      ),
                    )
                  : const Icon(Icons.event_outlined, color: _gold),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  event.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _gold,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  event.description.isEmpty
                      ? 'Belum ada deskripsi kegiatan.'
                      : event.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color(0xFFD9C9C0),
                    fontSize: 9,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 7),
                SizedBox(
                  height: 28,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _terracotta,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      textStyle: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () {
                      final onOpenEvent = widget.onOpenEvent;
                      if (onOpenEvent == null) {
                        _navigateToTab(3);
                      } else {
                        onOpenEvent(event.name);
                      }
                    },
                    icon: const Text('Ikuti Acara'),
                    label: const Icon(Icons.chevron_right, size: 17),
                    iconAlignment: IconAlignment.start,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArticleCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _brown,
        borderRadius: BorderRadius.circular(19),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1F4B291F), blurRadius: 12, offset: Offset(0, 5)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration:
                const BoxDecoration(color: _gold, shape: BoxShape.circle),
            child: const Icon(Icons.article_outlined, color: _brown, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Informasi Kampung Budaya',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Belum ada artikel tersedia.',
                  style: TextStyle(
                    color: Color(0xFFD9C9C0),
                    fontSize: 9,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: _gold,
                      foregroundColor: _brown,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      minimumSize: const Size(0, 32),
                      textStyle: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: widget.onOpenArticle,
                    icon: const Text('Lihat Artikel'),
                    label: const Icon(Icons.arrow_forward, size: 14),
                    iconAlignment: IconAlignment.end,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
