import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polowijen_mobile/features/event/data/event_repository.dart';
import 'package:polowijen_mobile/features/event/domain/entities/cultural_event.dart';
import 'package:polowijen_mobile/features/home/presentation/pages/home_screen.dart';

class _EmptyEventRepository extends EventRepository {
  @override
  Future<List<CulturalEvent>> getEvents() async => [];
}

void main() {
  testWidgets('reviews show an empty state and rating reports the missing API',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: HomeScreen(eventRepository: _EmptyEventRepository())),
    );

    await tester.tap(find.text('Lihat Ulasan'));
    await tester.pumpAndSettle();
    expect(find.text('0.0 / 5 dari 0 ulasan'), findsOneWidget);
    expect(find.text('Belum ada ulasan pengunjung.'), findsOneWidget);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Beri rating'));
    await tester.pumpAndSettle();
    expect(find.text('API ulasan belum tersedia.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
