import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tepilog/app/theme.dart';

void main() {
  testWidgets('the outline of a focused field has no gap for its label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: TextField(decoration: AppTheme.labelled('Kata sandi'))),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();

    final border = find.descendant(
      of: find.byType(InputDecorator),
      matching: find.byType(CustomPaint),
    );
    // An outline with a gap is an open path; a whole one is a rounded rectangle.
    expect(border.first, paints..rrect(style: PaintingStyle.stroke));
  });
}
