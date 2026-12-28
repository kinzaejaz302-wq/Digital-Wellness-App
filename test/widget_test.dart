
import 'package:flutter_test/flutter_test.dart';
import 'package:mad_sem_project/main.dart';

void main() {
  testWidgets('Digital Wellness app opens successfully',
          (WidgetTester tester) async {
        await tester.pumpWidget(MyApp());
        await tester.pump();

        expect(find.byType(MyApp), findsOneWidget);
      });
}
