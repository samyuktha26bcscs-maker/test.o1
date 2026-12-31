import 'package:flutter_test/flutter_test.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/utils/rainwater_calculator.dart';

void main() {
  testWidgets('App shell renders navigation', (tester) async {
    await tester.pumpWidget(const RainWaterApp());
    expect(find.text('Rainwise'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });

  test('calculates imperial rainwater volume', () {
    final estimate = calculateRainwater(
      roofArea: 1000,
      rainfall: 1,
      runoffCoefficient: 0.85,
      barrelCapacity: 55,
    );

    expect(estimate.collectedVolume, closeTo(529.55, 0.01));
    expect(estimate.barrelsNeeded, 10);
  });

  test('calculates metric rainwater volume', () {
    final estimate = calculateRainwater(
      roofArea: 100,
      rainfall: 25,
      runoffCoefficient: 0.85,
      barrelCapacity: 200,
      metric: true,
    );

    expect(estimate.collectedVolume, closeTo(2125, 0.01));
    expect(estimate.barrelsNeeded, 11);
  });
}
