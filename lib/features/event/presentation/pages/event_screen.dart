import 'package:flutter/material.dart';

import '../../../../core/utils/url_helper.dart';
import '../../data/event_repository.dart';
import '../../domain/entities/cultural_event.dart';
import '../controllers/event_controller.dart';

class EventScreen extends StatefulWidget {
  const EventScreen({
    this.onOpenProfile,
    this.openEventName,
    this.openEventId,
    this.repository,
    this.refreshToken = 0,
    super.key,
  });

  final VoidCallback? onOpenProfile;
  final String? openEventName;
  final String? openEventId;
  final EventRepository? repository;
  final int refreshToken;

  @override
  State<EventScreen> createState() => _EventScreenState();
}

class _EventScreenState extends State<EventScreen> {
  static const _brown = Color(0xFF4B291F);
  static const _gold = Color(0xFFC99B45);
  static const _cream = Color(0xFFFFF7EA);
  static const _terracotta = Color(0xFFA44132);

  late final EventController _controller;

  @override
  void initState() {
    super.initState();
    _controller = EventController(repository: widget.repository);
    _controller.selectById(widget.openEventId);
    _controller.selectByName(widget.openEventName);
  }

  @override
  void didUpdateWidget(covariant EventScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final eventName = widget.openEventName;
    final eventId = widget.openEventId;
    if (eventId != null && eventId != oldWidget.openEventId) {
      _controller.selectById(eventId);
    } else if (eventName != null && eventName != oldWidget.openEventName) {
      _controller.selectByName(eventName);
    }
    if (widget.refreshToken != oldWidget.refreshToken) {
      _controller.refresh();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final selected = _controller.selectedEvent;
            return selected == null
                ? _buildEventList()
                : _buildEventDetail(selected);
          },
        ),
      ),
    );
  }

  Widget _buildEventList() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: _buildEventContent(),
        ),
      ],
    );
  }

  Widget _buildEventContent() {
    if (_controller.events.isEmpty && _controller.isLoading) {
      return const Center(child: Text('Memuat event...'));
    }
    if (_controller.events.isEmpty && _controller.errorMessage != null) {
      return _buildLoadError(_controller.errorMessage!);
    }
    if (_controller.events.isEmpty) {
      return RefreshIndicator(
        onRefresh: _controller.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 180),
            Center(child: Text('Belum ada event tersedia.')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
        children: [
          if (_controller.errorMessage != null)
            _buildInlineError(_controller.errorMessage!),
          _buildIntroductionBanner(),
          const SizedBox(height: 16),
          const Text(
            'Event & Kegiatan',
            style: TextStyle(
              color: _brown,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Jelajahi ragam budaya dan tradisi Polowijen.',
            style: TextStyle(
              color: Color(0xFF837469),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Kegiatan Terdekat',
            style: TextStyle(
              color: _brown,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          if (_controller.featuredEvent case final event?)
            _buildFeaturedEvent(event),
          const SizedBox(height: 14),
          const Text(
            'Jelajahi Kegiatan',
            style: TextStyle(
              color: _brown,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          for (final event in _controller.otherEvents) ...[
            _buildCompactEvent(event),
            const SizedBox(height: 8),
          ],
          if (_controller.historyEvents.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Riwayat Event',
              style: TextStyle(
                color: _brown,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            for (final event in _controller.historyEvents) ...[
              _buildCompactEvent(event),
              const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: 2),
          const Text(
            'Informasi waktu dan lokasi akan dilengkapi setelah tersedia.',
            style: TextStyle(
              color: Color(0xFF837469),
              fontSize: 9,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadError(String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _controller.refresh,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );

  Widget _buildInlineError(String message) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          'Data mungkin belum terbaru: $message Tarik layar untuk mencoba lagi.',
          style: const TextStyle(color: Colors.red),
        ),
      );

  Widget _buildHeader() {
    return Container(
      height: 70,
      padding: const EdgeInsets.fromLTRB(16, 9, 12, 9),
      decoration: const BoxDecoration(
        color: _terracotta,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kampung Budaya Polowijen',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Informasi & Kegiatan Budaya',
                  style: TextStyle(color: Color(0xFFFFE9D2), fontSize: 9),
                ),
              ],
            ),
          ),
          Material(
            color: _cream,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Profil',
              onPressed: widget.onOpenProfile,
              icon: const Icon(Icons.person_outline, color: _terracotta),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntroductionBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 164,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset('assets/images/topeng.jpg', fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x11000000), Color(0xCC000000)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.temple_buddhist,
                          color: Colors.white, size: 12),
                      SizedBox(width: 4),
                      Text(
                        'Budaya Polowijen',
                        style: TextStyle(color: Colors.white, fontSize: 9),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Pengenalan Budaya\nPolowijen',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jelajahi kekayaan budaya, tradisi, dan kegiatan masyarakat Polowijen.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 9,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedEvent(CulturalEvent event) {
    return Material(
      color: _brown,
      borderRadius: BorderRadius.circular(13),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('featured-event-${event.name}'),
        onTap: () => _controller.open(event),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _eventThumbnail(event.imagePath, 74, 78),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.name,
                      style: const TextStyle(
                        color: _gold,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      event.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFE3D2C4),
                        fontSize: 9,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 7),
                    _detailButton(event, compact: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactEvent(CulturalEvent event) {
    return Material(
      color: _brown,
      borderRadius: BorderRadius.circular(13),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('event-${event.name}'),
        onTap: () => _controller.open(event),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Row(
            children: [
              _eventThumbnail(event.imagePath, 64, 72),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _gold,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      event.shortDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFE3D2C4),
                        fontSize: 8,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 5),
                    _detailButton(event, compact: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _eventThumbnail(String path, double width, double height) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: _eventImage(
        path,
        width: width,
        height: height,
      ),
    );
  }

  Widget _eventImage(
    String path, {
    double? width,
    double? height,
  }) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imagePlaceholder(width, height),
      );
    }
    if (path.startsWith('assets/')) {
      return Image.asset(path, width: width, height: height, fit: BoxFit.cover);
    }
    return _imagePlaceholder(width, height);
  }

  Widget _imagePlaceholder(double? width, double? height) => Container(
        width: width,
        height: height,
        color: const Color(0xFFE7D8C8),
        child: const Icon(Icons.image_not_supported_outlined),
      );

  Widget _detailButton(CulturalEvent event, {required bool compact}) {
    return FilledButton.icon(
      key: ValueKey('open-event-${event.name}'),
      onPressed: () => _controller.open(event),
      style: FilledButton.styleFrom(
        backgroundColor: _terracotta,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: compact ? 9 : 13),
        minimumSize: Size(0, compact ? 29 : 38),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: TextStyle(
          fontSize: compact ? 9 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.arrow_forward, size: 13),
      label: const Text('Lihat Detail'),
    );
  }

  Widget _buildEventDetail(CulturalEvent event) {
    return Column(
      children: [
        SizedBox(
          height: 225,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _eventImage(event.imagePath),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x44000000),
                      Colors.transparent,
                      Color(0xFFFFF7EA),
                    ],
                    stops: [0, 0.55, 1],
                  ),
                ),
              ),
              Positioned(
                left: 12,
                top: 10,
                child: Material(
                  color: _cream.withValues(alpha: 0.95),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Kembali ke daftar event',
                    onPressed: _controller.close,
                    icon: const Icon(Icons.arrow_back, color: _brown),
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 10,
                child: Text(
                  event.name,
                  style: const TextStyle(
                    color: _brown,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
            children: [
              Text(
                event.subtitle,
                style: const TextStyle(
                  color: Color(0xFF75665B),
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'Tentang Kegiatan',
                style: TextStyle(
                  color: _brown,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                event.description,
                style: const TextStyle(
                  color: Color(0xFF75665B),
                  fontSize: 11,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      [
                        event.formattedDate,
                        if (event.time?.isNotEmpty == true) event.time!,
                      ].join(' · '),
                      style: const TextStyle(
                        color: Color(0xFF75665B),
                        fontSize: 10,
                      ),
                    ),
                  ),
                  if (event.location?.isNotEmpty == true)
                    IconButton(
                      tooltip: 'Petunjuk lokasi',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _openLocation(event.location!),
                      icon: const Icon(Icons.map_outlined, color: _brown),
                    )
                  else
                    const Text(
                      'Lokasi belum tersedia',
                      style: TextStyle(color: Color(0xFF75665B), fontSize: 9),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _buildTicketInformation(event),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTicketInformation(CulturalEvent event) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: _brown,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kuota',
            style: TextStyle(color: _gold, fontSize: 9),
          ),
          Text(
            event.formattedEventCapacity,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
          const SizedBox(height: 10),
          const Text(
            'Harga Tiket',
            style: TextStyle(color: _gold, fontSize: 9),
          ),
          Text(
            event.formattedPrice,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Future<void> _openLocation(String location) async {
    final launched = await UrlHelper.openMaps(location);
    if (!launched && mounted) {
      UrlHelper.showLaunchError(context, 'Peta tidak dapat dibuka.');
    }
  }
}
