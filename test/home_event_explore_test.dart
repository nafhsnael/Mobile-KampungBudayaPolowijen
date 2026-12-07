import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polowijen_mobile/features/dashboard/presentation/pages/main_container_screen.dart';
import 'package:polowijen_mobile/features/event/data/event_repository.dart';
import 'package:polowijen_mobile/features/event/domain/entities/cultural_event.dart';
import 'package:polowijen_mobile/features/home/presentation/pages/explore_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/content_fixtures.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('home opens a dedicated page with Admin event cards',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _MutableEventRepository([
      _event('1', 'Festival Topeng'),
      _event('2', 'Batik Polowijen'),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        home: MainContainerScreen(
          userName: 'Tester',
          eventRepository: repository,
          packageRepository: FixturePackageRepository(),
          umkmRepository: FixtureUmkmRepository(),
          profileRepository: FixtureProfileRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jelajahi Sekarang'), findsOneWidget);
    expect(find.byKey(const ValueKey('explore-event-card-1')), findsNothing);

    await tester.tap(find.text('Jelajahi Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Jelajahi Polowijen'), findsOneWidget);
    expect(find.byKey(const ValueKey('explore-event-card-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('explore-event-card-2')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('explore-event-card-1')),
        matching: find.byIcon(Icons.theater_comedy),
      ),
      findsWidgets,
    );

    await tester.tap(find.byKey(const ValueKey('explore-event-card-1')));
    await tester.pumpAndSettle();
    expect(find.text('Festival Topeng'), findsWidgets);
    expect(find.text('Deskripsi Festival Topeng'), findsOneWidget);

    await tester.tap(find.text('Lihat detail event'));
    await tester.pumpAndSettle();
    expect(find.text('Festival Topeng'), findsWidgets);
  });

  testWidgets('shows empty message only after API returns no events',
      (tester) async {
    final response = Completer<List<CulturalEvent>>();
    final repository = _PendingEventRepository(response);

    await tester.pumpWidget(
      MaterialApp(
        home: ExploreScreen(
          onBack: () {},
          onOpenEvent: (_) {},
          repository: repository,
        ),
      ),
    );

    expect(find.text('Belum ada cerita tersedia.'), findsNothing);
    response.complete([]);
    await tester.pumpAndSettle();
    expect(find.text('Belum ada cerita tersedia.'), findsOneWidget);
  });
}

CulturalEvent _event(String id, String name) => CulturalEvent(
      id: id,
      iconKey: 'theater',
      name: name,
      subtitle: name,
      shortDescription: name,
      description: 'Deskripsi $name',
      imagePath: '',
      date: DateTime(2030, 10, 25),
    );

class _MutableEventRepository extends EventRepository {
  _MutableEventRepository(this.events);

  List<CulturalEvent> events;

  @override
  Future<List<CulturalEvent>> getEvents() async => events;
}

class _PendingEventRepository extends EventRepository {
  _PendingEventRepository(this.response);

  final Completer<List<CulturalEvent>> response;

  @override
  Future<List<CulturalEvent>> getEvents() => response.future;
}
