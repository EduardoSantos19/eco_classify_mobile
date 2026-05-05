import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eco_classify_mobile/main.dart';

void main() {
  testWidgets('App carrega corretamente', (WidgetTester tester) async {
    await tester.pumpWidget(const EcoClassifyApp());

    // Verifica se o app carrega sem erros
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}