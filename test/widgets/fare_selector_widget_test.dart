import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nex_ride_app/shared/widgets/fare_selector.dart';

void main() {
  testWidgets('FareSelector displays correct boundaries and increments/decrements', (tester) async {
    int selectedFare = 310;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return FareSelector(
                currentFare: selectedFare,
                recommendedFare: 310,
                minFare: 280,
                maxFare: 470,
                step: 10,
                currency: 'PKR',
                onFareChanged: (val) {
                  setState(() {
                    selectedFare = val;
                  });
                },
              );
            },
          ),
        ),
      ),
    );

    // Verify current fare and recommended labels
    expect(find.text('PKR 310'), findsOneWidget);
    expect(find.text('Min: PKR 280'), findsOneWidget);
    expect(find.text('Max: PKR 470'), findsOneWidget);

    // Tap '+' increment button
    final plusBtn = find.byIcon(Icons.add_rounded);
    await tester.tap(plusBtn);
    await tester.pumpAndSettle();

    expect(selectedFare, 320);
    expect(find.text('PKR 320'), findsOneWidget);

    // Tap '-' decrement button twice
    final minusBtn = find.byIcon(Icons.remove_rounded);
    await tester.tap(minusBtn);
    await tester.pumpAndSettle();
    expect(selectedFare, 310);

    await tester.tap(minusBtn);
    await tester.pumpAndSettle();
    expect(selectedFare, 300);
  });
}
