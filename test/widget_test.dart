import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bynas/main.dart';

void main() {
  testWidgets('App builds successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the SplashScreen or initial route is loaded
    // (Adjust 'SplashScreen' to whatever widget your app actually loads first)
    expect(find.byType(MaterialApp), findsOneWidget); 
  });
}
