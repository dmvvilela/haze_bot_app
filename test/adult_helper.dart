import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> solveGate(WidgetTester tester) async {
  final question = tester
      .widget<Text>(find.byKey(const Key('adult-question')))
      .data!;
  final numbers = RegExp(
    r'\d+',
  ).allMatches(question).map((m) => int.parse(m[0]!));
  expect(numbers, hasLength(2));
  await tester.enterText(
    find.byKey(const Key('adult-answer')),
    '${numbers.first * numbers.last}',
  );
  await tester.pump();
}
