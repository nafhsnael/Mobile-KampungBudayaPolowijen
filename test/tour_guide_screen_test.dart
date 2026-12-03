import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:polowijen_mobile/features/dashboard/presentation/pages/main_container_screen.dart';
import 'package:polowijen_mobile/features/ai/domain/entities/tour_activity.dart';
import 'package:polowijen_mobile/features/ai/domain/repositories/gemini_client.dart';
import 'package:polowijen_mobile/features/ai/domain/repositories/tour_activity_repository.dart';
import 'package:polowijen_mobile/features/ai/presentation/pages/tour_guide_screen.dart';
import 'package:polowijen_mobile/features/ai/domain/usecases/create_tour_itinerary.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows an empty state when no activity source is available',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: TourGuideScreen(
          createTourItinerary: CreateTourItinerary(
            activityRepository: _EmptyActivityRepository(),
            geminiClient: _UnusedGeminiClient(),
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '3');
    await tester.tap(find.text('Budaya'));
    await tester.tap(find.byKey(const ValueKey('create-itinerary')));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada data aktivitas untuk menyusun itinerary.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard AI logo opens the tour guide', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: MainContainerScreen(userName: 'Tester')),
    );
    await tester.pump();
    expect(find.byTooltip('Buka AI Personal Tour Guide'), findsOneWidget);

    await tester.tap(find.byTooltip('Buka AI Personal Tour Guide'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('AI Personal Tour Guide'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _EmptyActivityRepository implements TourActivityRepository {
  @override
  Future<List<TourActivity>> loadActivities() async => const [];
}

class _UnusedGeminiClient implements GeminiClient {
  @override
  Future<String> generateContent(String prompt) {
    throw StateError(
        'Gemini should not be called without retrieved activities.');
  }
}
