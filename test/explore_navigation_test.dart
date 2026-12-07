import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polowijen_mobile/features/home/presentation/pages/explore_screen.dart';
import 'package:polowijen_mobile/features/dashboard/presentation/pages/main_container_screen.dart';
import 'package:polowijen_mobile/features/event/data/event_repository.dart';
import 'package:polowijen_mobile/features/event/domain/entities/cultural_event.dart';
import 'package:polowijen_mobile/features/package/data/package_repository.dart';
import 'package:polowijen_mobile/features/package/domain/entities/package_entities.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/content_fixtures.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('explore shows empty state when Admin has no events',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ExploreScreen(
          onBack: () {},
          onOpenEvent: (_) {},
          repository: _EmptyEventRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Jelajahi Polowijen'), findsOneWidget);
    expect(find.text('Belum ada cerita tersedia.'), findsOneWidget);
    expect(find.text('Seni & Topeng'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('re-entering the package tab reloads admin content',
      (tester) async {
    final packageRepository = _ReloadablePackageRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: MainContainerScreen(
          eventRepository: FixtureEventRepository(),
          packageRepository: packageRepository,
          umkmRepository: FixtureUmkmRepository(),
          userName: 'Tester',
        ),
      ),
    );
    await tester.pumpAndSettle();

    packageRepository.packageName = 'Paket hasil perubahan admin';
    await tester.tap(find.byIcon(Icons.groups_outlined));
    await tester.pumpAndSettle();

    expect(packageRepository.loadCount, greaterThanOrEqualTo(2));
    expect(find.text('Paket hasil perubahan admin'), findsOneWidget);
  });
}

class _EmptyEventRepository extends EventRepository {
  @override
  Future<List<CulturalEvent>> getEvents() async => [];
}

class _ReloadablePackageRepository extends PackageRepository {
  int loadCount = 0;
  String packageName = 'Paket awal';

  @override
  Future<List<VisitPackage>> getPackages() async {
    loadCount++;
    return [
      VisitPackage(
        name: packageName,
        description: 'Paket untuk tes sinkronisasi.',
        pricePerPerson: 50000,
        duration: '3 jam',
        facilities: const [],
      ),
    ];
  }

  @override
  Future<List<RoutineActivity>> getActivities() async => const [];
}
