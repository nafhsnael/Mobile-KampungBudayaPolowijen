import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polowijen_mobile/features/event/data/event_repository.dart';
import 'package:polowijen_mobile/features/event/domain/entities/cultural_event.dart';
import 'package:polowijen_mobile/features/event/presentation/pages/event_screen.dart';

import 'helpers/content_fixtures.dart';

void main() {
  testWidgets('each event card opens its detail page', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: EventScreen(repository: FixtureEventRepository())),
    );
    await tester.pumpAndSettle();

    for (final eventName in [
      'Tari Topeng',
      'Festival Batik Polowijen',
      'Megengan & Nyadran',
    ]) {
      final detailButton = find.byKey(ValueKey('open-event-$eventName'));
      await tester.ensureVisible(detailButton);
      await tester.tap(detailButton);
      await tester.pumpAndSettle();

      expect(find.text(eventName), findsOneWidget);
      expect(find.text('Tentang Kegiatan'), findsOneWidget);
      expect(find.text('120 Kursi'), findsOneWidget);
      expect(find.text('Rp. 50.000 / Orang'), findsOneWidget);

      await tester.tap(find.byTooltip('Kembali ke daftar event'));
      await tester.pumpAndSettle();
      expect(find.text('Event & Kegiatan'), findsOneWidget);
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('preserves admin event details and separates event history',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: EventScreen(
          repository: _EventRepository([
            _event('upcoming', 'Event Admin', 'Upcoming'),
            _event('completed', 'Event Selesai', 'Completed'),
          ]),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Riwayat Event'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('featured-event-Event Admin')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('event-Event Selesai')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('open-event-Event Admin')));
    await tester.pumpAndSettle();
    expect(find.text('75 Orang'), findsOneWidget);
    expect(find.text('Gratis'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _EventRepository extends EventRepository {
  _EventRepository(this.events);

  final List<CulturalEvent> events;

  @override
  Future<List<CulturalEvent>> getEvents() async => events;
}

CulturalEvent _event(String id, String name, String status) => CulturalEvent(
      id: id,
      name: name,
      subtitle: 'Deskripsi dari admin',
      shortDescription: 'Deskripsi dari admin',
      description: 'Deskripsi dari admin',
      imagePath: '',
      date: DateTime(2026, 12, 10),
      quota: 75,
      price: 0,
      capacity: '75 Orang',
      ticketPrice: 'Gratis',
      status: status,
    );
