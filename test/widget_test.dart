// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('LifeQuestApp loads and shows app bar', (WidgetTester tester) async {
    await tester.pumpWidget(const LifeQuestApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('LifeQuest RPG'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
  });
}
