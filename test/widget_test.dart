import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:event_checkin_app/app.dart';

void main() {
  testWidgets('App starts', (tester) async {
    await tester.pumpWidget(const EventCheckInApp());
    await tester.pumpAndSettle();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}