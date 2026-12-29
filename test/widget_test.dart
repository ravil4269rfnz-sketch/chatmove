import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter/material.dart' show CheckboxListTile, DropdownButtonFormField;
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
    await tester.scrollUntilVisible(
      find.textContaining('Перенос истории чатов'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Перенос истории чатов'), findsOneWidget);
  });
  testWidgets('requires all five safety checks before starting migration', (tester) async {
    await tester.pumpWidget(const ChatMoveApp());

    await tester.scrollUntilVisible(
      find.text('WhatsApp обновлён на обоих телефонах.'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final checks = find.byType(CheckboxListTile);
    expect(checks, findsNWidgets(5));

    for (var i = 0; i < 5; i++) {
      await tester.ensureVisible(checks.at(i));
      await tester.tap(checks.at(i));
      await tester.pumpAndSettle();
    }

    await tester.scrollUntilVisible(
      find.text('Начать перенос WhatsApp'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('5/5'), findsOneWidget);
    expect(find.text('Все 5 проверок пройдены. Можно начинать перенос.'), findsOneWidget);
  });


  testWidgets('shows local device diagnostics entry point', (tester) async {
    await tester.pumpWidget(const ChatMoveApp());
    await tester.scrollUntilVisible(
      find.text('Проверить этот телефон'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('ДАННЫЕ ЭТОГО ТЕЛЕФОНА'), findsOneWidget);
    expect(find.text('Проверить этот телефон'), findsOneWidget);
  });

  testWidgets('diagnostics shows advice for missing chats', (tester) async {
    await tester.pumpWidget(const ChatMoveApp());

    await tester.scrollUntilVisible(
      find.text('ДИАГНОСТИКА ПРОБЛЕМ'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    final issuePicker = find.byType(DropdownButtonFormField<String>).last;
    await tester.ensureVisible(issuePicker);
    await tester.tap(issuePicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('После переноса нет чатов').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Не удаляйте WhatsApp со старого телефона'), findsOneWidget);
  });

}
