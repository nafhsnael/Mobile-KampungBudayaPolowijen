import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polowijen_mobile/core/config/routes.dart';
import 'package:polowijen_mobile/features/event/data/event_repository.dart';
import 'package:polowijen_mobile/features/event/domain/entities/cultural_event.dart';
import 'package:polowijen_mobile/features/home/data/review_repository.dart';
import 'package:polowijen_mobile/features/home/domain/entities/visitor_review.dart';
import 'package:polowijen_mobile/features/home/presentation/pages/home_screen.dart';

class _EmptyEventRepository extends EventRepository {
  @override
  Future<List<CulturalEvent>> getEvents() async => [];
}

class _FakeReviewRepository extends ReviewRepository {
  _FakeReviewRepository({
    this.loggedIn = false,
    this.pages = const [],
  });

  final bool loggedIn;
  final List<ReviewPage> pages;

  @override
  Future<bool> isLoggedIn() async => loggedIn;

  @override
  Future<ReviewSummary> getSummary() async => const ReviewSummary(
        averageRating: 4.5,
        reviewCount: 2,
      );

  @override
  Future<ReviewPage> getReviews({required int page}) async {
    return pages[page - 1];
  }

  @override
  Future<VisitorReview?> getMyReview() async => null;
}

class _RetryReviewRepository extends ReviewRepository {
  int attempts = 0;

  @override
  Future<bool> isLoggedIn() async => false;

  @override
  Future<ReviewSummary> getSummary() async =>
      const ReviewSummary(averageRating: 0, reviewCount: 0);

  @override
  Future<ReviewPage> getReviews({required int page}) async {
    attempts += 1;
    if (attempts == 1) throw StateError('Gangguan jaringan.');
    return const ReviewPage(reviews: [], hasMore: false);
  }
}

VisitorReview _review(String id, String name) => VisitorReview(
      id: id,
      name: name,
      comment: 'Pengalaman yang menyenangkan.',
      rating: 5,
      submittedAt: DateTime(2026, 10, 8),
    );

void main() {
  Future<void> openReviews(
    WidgetTester tester, {
    required ReviewRepository repository,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(
          eventRepository: _EmptyEventRepository(),
          reviewRepository: repository,
        ),
        routes: {
          AppRoutes.login: (_) => const Scaffold(
                body: Text('Login destination'),
              ),
        },
      ),
    );
    await tester.tap(find.text('Lihat Ulasan'));
    await tester.pumpAndSettle();
  }

  testWidgets('reviews show API summary, empty state, and login action',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await openReviews(
      tester,
      repository: _FakeReviewRepository(
        pages: [const ReviewPage(reviews: [], hasMore: false)],
      ),
    );

    expect(find.text('4.5 / 5 dari 2 ulasan'), findsOneWidget);
    expect(find.text('Belum ada ulasan dari pengunjung.'), findsOneWidget);
    await tester.tap(find.text('Login untuk memberi ulasan'));
    await tester.pumpAndSettle();
    expect(find.text('Login destination'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reviews load additional API pages', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await openReviews(
      tester,
      repository: _FakeReviewRepository(
        loggedIn: true,
        pages: [
          ReviewPage(reviews: [_review('one', 'Ayu')], hasMore: true),
          ReviewPage(reviews: [_review('two', 'Budi')], hasMore: false),
        ],
      ),
    );

    expect(find.text('Ayu'), findsOneWidget);
    expect(find.text('Budi'), findsNothing);
    await tester.tap(find.text('Muat lebih banyak'));
    await tester.pumpAndSettle();
    expect(find.text('Budi'), findsOneWidget);
    expect(find.text('Muat lebih banyak'), findsNothing);
  });

  testWidgets('empty-state retry refetches reviews after a network error',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _RetryReviewRepository();
    await openReviews(tester, repository: repository);

    expect(find.text('Gangguan jaringan.'), findsOneWidget);
    expect(repository.attempts, 1);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(repository.attempts, 2);
    expect(find.text('Belum ada ulasan dari pengunjung.'), findsOneWidget);
  });
}
