import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/main.dart';

void main() {
  testWidgets('Learning Dashboard loads student identity and courses', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Learning Dashboard'), findsOneWidget);
    expect(find.textContaining('2415051083'), findsWidgets);
    expect(find.textContaining('Moch Rafael Firzallah'), findsWidgets);
    expect(find.text('Git & GitHub'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Simpan Catatan'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField), 'Latihan widget selesai');
    await tester.tap(find.text('Simpan Catatan'));
    await tester.pump();

    expect(find.text('Latihan widget selesai'), findsWidgets);
  });
}
