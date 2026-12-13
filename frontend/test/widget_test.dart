
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_movie_recommender/main.dart';

void main() {
  testWidgets('Minimalist smoke test check routine', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MovieFinderApp());

    // FIXED: Changed CinePhiApp to MyApp to match your actual main.dart class definition
    expect(find.byType(MovieFinderApp), findsOneWidget);
  });
}
