import 'package:flutter_test/flutter_test.dart';
import 'package:chatmove/main.dart';

void main() {
  testWidgets('shows both migration directions', (tester) async {
    await tester.pumpWidget(const ChatMoveApp());
    expect(find.text('Android → iPhone'), findsOneWidget);
    expect(find.text('iPhone → Android'), findsOneWidget);
  });

  testWidgets('language toggle switches the interface to English', (tester) async {
    await tester.pumpWidget(const ChatMoveApp());
    await tester.tap(find.text('RU'));
    await tester.pumpAndSettle();
    expect(find.text('Your chats.\nOn your new phone.'), findsOneWidget);
    expect(find.text('TRANSFER DIRECTION'), findsOneWidget);
  });

  testWidgets('selecting iPhone to Android shows its transfer steps', (tester) async {
    await tester.pumpWidget(const ChatMoveApp());
    await tester.tap(find.text('iPhone → Android'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Перенос истории чатов'), findsOneWidget);
  });
}
