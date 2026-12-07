import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polowijen_mobile/features/home/presentation/pages/article_screen.dart';

void main() {
  testWidgets('shows the article content from the provided reference',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ArticleScreen(onBack: () {}),
        ),
      ),
    );

    expect(find.text('Kampung Budaya Polowijen'), findsOneWidget);
    expect(find.text('Ruang Hidup Budaya Malang'), findsOneWidget);
    expect(find.text('Jejak sejarah di tengah permukiman'), findsOneWidget);
    expect(find.text('Yang bisa dilakukan pengunjung'), findsOneWidget);
    expect(find.textContaining('berdiri pada 2017'), findsOneWidget);
    expect(find.text('Belum ada artikel tersedia.'), findsNothing);
  });
}
