import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/main.dart';

void main() {
  testWidgets('App launches and displays welcome message', (WidgetTester tester) async {
    await tester.pumpWidget(const RecetasApp());

    expect(find.text('Welcome to Recetas!'), findsOneWidget);
    expect(find.text('Your recipe companion'), findsOneWidget);
    expect(find.byIcon(Icons.restaurant_menu), findsOneWidget);
  });
}


