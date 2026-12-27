import 'package:flutter_test/flutter_test.dart';
import 'package:verve_app/main.dart';

void main() {
  testWidgets('Verve boots on Chats tab and navigates all 4 tabs', (tester) async {
    await tester.pumpWidget(const VerveApp());
    await tester.pumpAndSettle();

    expect(find.text('Verve'), findsOneWidget);
    expect(find.text('Ananya Sharma'), findsOneWidget);

    await tester.tap(find.text('Pay'));
    await tester.pumpAndSettle();
    expect(find.text('Pay & UPI'), findsOneWidget);
    expect(find.text('Savings Vaults'), findsOneWidget);

    await tester.tap(find.text('Feed'));
    await tester.pumpAndSettle();
    expect(find.text('Priya Nair'), findsOneWidget);

    await tester.tap(find.text('Discover'));
    await tester.pumpAndSettle();
    expect(find.text('Local Perks'), findsOneWidget);
  });
}
