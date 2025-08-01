// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_fund_advisor_app/main.dart';

void main() {
  testWidgets('Smart Fund Advisor app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SmartFundAdvisorApp());

    // Verify that the app title is displayed
    expect(find.text('Smart Fund Advisor'), findsOneWidget);
    
    // Verify that the welcome section is displayed
    expect(find.text('Welcome to Smart Fund Advisor'), findsOneWidget);
    
    // Verify that the get recommendations button is displayed
    expect(find.text('Get Recommendations'), findsOneWidget);
    
    // Verify that the overview section is displayed
    expect(find.text('Overview'), findsOneWidget);
    
    // Verify that quick actions are displayed
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Browse Funds'), findsOneWidget);
    expect(find.text('Get Recommendations'), findsOneWidget);
    expect(find.text('My Portfolio'), findsOneWidget);
    expect(find.text('Analysis'), findsOneWidget);
  });
}
