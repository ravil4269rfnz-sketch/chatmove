import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter/material.dart' show DropdownButtonFormField, FilledButton;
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

    final startButton = find.ancestor(
      of: find.text('Начать перенос WhatsApp'),
      matching: find.byWidgetPredicate((widget) => widget is FilledButton),
    );
    expect(tester.widget<FilledButton>(startButton).onPressed, isNull);

    const checks = [
      'WhatsApp обновлён на обоих телефонах.',
      'На обоих устройствах будет использоваться один номер.',
      'Оба телефона заряжены, Wi-Fi включён.',
      'WhatsApp ещё не активирован на новом телефоне.',
      'Я не буду стирать старый телефон до проверки чатов.',
    ];

    for (final label in checks) {
      final item = find.text(label);
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pump();
    }

    await tester.ensureVisible(find.text('Начать перенос WhatsApp'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(startButton).onPressed, isNotNull);
    expect(find.text('5/5'), findsOneWidget);
  });

  testWidgets('diagnostics shows advice for missing chats', (tester) async {
    await tester.pumpWidget(const ChatMoveApp());

    final issuePicker = find.byType(DropdownButtonFormField<String>).last;
    await tester.ensureVisible(issuePicker);
    await tester.tap(issuePicker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('После переноса нет чатов').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Не удаляйте WhatsApp со старого телефона'), findsOneWidget);
  });

}
