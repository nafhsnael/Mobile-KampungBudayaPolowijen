import 'package:flutter/material.dart';

import '../../../event/data/event_repository.dart';
import '../../../event/domain/entities/cultural_event.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    required this.onBack,
    required this.onOpenEvent,
    this.onOpenEventById,
    this.repository,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onOpenEvent;
  final ValueChanged<String>? onOpenEventById;
  final EventRepository? repository;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _brown = Color(0xFF4B291F);
  static const _gold = Color(0xFFC99B45);
  static const _cream = Color(0xFFFFF7EA);
  static const _sand = Color(0xFFEFE6D5);

  late final EventRepository _repository =
      widget.repository ?? EventRepository();
  List<CulturalEvent> _events = [];
  CulturalEvent? _selectedEvent;
  String _query = '';
  String? _error;
  bool _isLoading = true;

  List<CulturalEvent> get _filteredEvents {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _events;
    return _events
        .where(
          (event) =>
              event.name.toLowerCase().contains(query) ||
              event.description.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final events = await _repository.getEvents();
      if (!mounted) return;
      setState(() {
        _events = events;
        if (_selectedEvent != null) {
          _selectedEvent = events.cast<CulturalEvent?>().firstWhere(
                (event) => _selectedEvent!.id != null
                    ? event?.id == _selectedEvent!.id
                    : event?.name == _selectedEvent!.name,
                orElse: () => null,
              );
        }
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Bad state: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  IconData _iconFor(String key) {
    switch (key) {
      case 'theater':
        return Icons.theater_comedy;
      case 'dance':
        return Icons.accessibility_new;
      case 'craft':
        return Icons.local_florist_outlined;
      case 'community':
        return Icons.groups;
      default:
        return Icons.event;
    }
  }

  Future<void> _showSearch() async {
    final query = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cari kegiatan'),
        content: TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Nama atau deskripsi kegiatan',
            prefixIcon: Icon(Icons.search),
          ),
          onSubmitted: (value) => Navigator.pop(dialogContext, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );

    if (query == null || !mounted) return;
    setState(() {
      _query = query;
      _selectedEvent = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvent = _selectedEvent;
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(selectedEvent),
            Expanded(
              child: selectedEvent == null
                  ? _buildEventGrid()
                  : _buildEventDetail(selectedEvent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(CulturalEvent? event) {
    return Container(
      height: 72,
      padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
      decoration: const BoxDecoration(
        color: _brown,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
      child: Row(
        children: [
          Material(
            color: _cream,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: event == null ? 'Kembali ke Home' : 'Kembali ke Jelajah',
              onPressed: event == null
                  ? widget.onBack
                  : () => setState(() {
                        _selectedEvent = null;
                      }),
              icon: const Icon(Icons.arrow_back, color: _brown, size: 20),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event?.name ?? 'Jelajahi Polowijen',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _gold,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  event == null
                      ? 'Temukan pesona budaya lokal Malang'
                      : 'Informasi kegiatan budaya',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _cream, fontSize: 9),
                ),
              ],
            ),
          ),
          Material(
            color: _gold,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Cari kegiatan',
              onPressed: _showSearch,
              icon: const Icon(Icons.search, color: _brown, size: 21),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventGrid() {
    if (_isLoading && _events.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _events.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Gagal memuat kegiatan: $_error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: _brown),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _loadEvents,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (_events.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Belum ada cerita tersedia.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _brown),
          ),
        ),
      );
    }

    final events = _filteredEvents;
    return RefreshIndicator(
      onRefresh: _loadEvents,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  'Pembaruan kegiatan gagal: $_error',
                  style: const TextStyle(color: Colors.red, fontSize: 11),
                ),
              ),
            ),
          _buildHero(_events.first),
          const SizedBox(height: 20),
          const Text(
            'Mau menjelajahi apa?',
            style: TextStyle(
              color: _brown,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          if (events.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Tidak ada kegiatan yang cocok dengan pencarian.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _brown, fontSize: 12),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: events.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.08,
              ),
              itemBuilder: (context, index) => _buildEventCard(events[index]),
            ),
        ],
      ),
    );
  }

  Widget _buildHero(CulturalEvent event) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 150,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _eventImage(event, fit: BoxFit.cover),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0x994B291F), Colors.transparent],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 210,
                  child: Text(
                    'Cerita budaya hidup di setiap langkah.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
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

  Widget _buildEventCard(CulturalEvent event) {
    return Material(
      color: _sand,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('explore-event-card-${event.id ?? event.name}'),
        onTap: () => setState(() => _selectedEvent = event),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _eventImage(event, fit: BoxFit.cover)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: _brown,
                    child:
                        Icon(_iconFor(event.iconKey), color: _cream, size: 15),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      event.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _brown,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: _brown, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventDetail(CulturalEvent event) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 18),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 190,
            child: _eventImage(event, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: _brown,
              child: Icon(_iconFor(event.iconKey), color: _cream, size: 17),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                event.name,
                style: const TextStyle(
                  color: _brown,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          event.description.isEmpty
              ? 'Deskripsi kegiatan belum tersedia.'
              : event.description,
          style: const TextStyle(
            color: Color(0xFF75665B),
            fontSize: 12,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          decoration: BoxDecoration(
            color: _sand,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildEventFact(
                  Icons.calendar_today,
                  'Tanggal',
                  event.formattedDate,
                ),
              ),
              Container(
                width: 1,
                height: 44,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: const Color(0xFFE2D1B5),
              ),
              Expanded(
                child: _buildEventFact(
                  Icons.people_outline,
                  'Kuota',
                  event.quota?.toString() ?? 'Belum ditentukan',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              final eventId = event.id;
              if (eventId != null &&
                  eventId.isNotEmpty &&
                  widget.onOpenEventById != null) {
                widget.onOpenEventById!(eventId);
              } else {
                widget.onOpenEvent(event.name);
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: _brown,
              foregroundColor: _cream,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            icon: const Icon(Icons.open_in_new, size: 16),
            label: const Text('Lihat detail event'),
          ),
        ),
      ],
    );
  }

  Widget _buildEventFact(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: _brown, size: 14),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                color: _brown,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFF75665B), fontSize: 9),
        ),
      ],
    );
  }

  Widget _eventImage(CulturalEvent event, {required BoxFit fit}) {
    final imagePath = event.imagePath.trim();
    if (imagePath.isEmpty) return _imageFallback(event);

    Widget imageFallback(
      BuildContext context,
      Object error,
      StackTrace? stackTrace,
    ) =>
        _imageFallback(event);

    return imagePath.startsWith('http')
        ? Image.network(
            imagePath,
            fit: fit,
            errorBuilder: imageFallback,
          )
        : Image.asset(
            imagePath,
            fit: fit,
            errorBuilder: imageFallback,
          );
  }

  Widget _imageFallback(CulturalEvent event) {
    return ColoredBox(
      color: const Color(0xFFD8C7AD),
      child: Center(
        child: Icon(_iconFor(event.iconKey), color: _brown, size: 38),
      ),
    );
  }
}
