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

    const labels = [
      'WhatsApp обновлён на обоих телефонах.',
      'На обоих устройствах будет использоваться один номер.',
      'Оба телефона заряжены, Wi-Fi включён.',
      'WhatsApp ещё не активирован на новом телефоне.',
      'Я не буду стирать старый телефон до проверки чатов.',
    ];

    expect(find.byType(CheckboxListTile), findsNWidgets(5));
    for (final label in labels) {
      final labelFinder = find.text(label);
      await tester.ensureVisible(labelFinder);
      await tester.tap(labelFinder);
      await tester.pumpAndSettle();
    }

    final tiles = tester.widgetList<CheckboxListTile>(find.byType(CheckboxListTile));
    expect(tiles.every((tile) => tile.value == true), isTrue);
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


  testWidgets('launches the guided transfer assistant after safety checks', (tester) async {
    await tester.pumpWidget(const ChatMoveApp());
    const labels = [
      'WhatsApp обновлён на обоих телефонах.',
      'На обоих устройствах будет использоваться один номер.',
      'Оба телефона заряжены, Wi-Fi включён.',
      'WhatsApp ещё не активирован на новом телефоне.',
      'Я не буду стирать старый телефон до проверки чатов.',
    ];
    for (final label in labels) {
      await tester.scrollUntilVisible(
        find.text(label), 250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    await tester.scrollUntilVisible(
      find.text('Запустить мастер переноса'), 250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Запустить мастер переноса'));
    await tester.pumpAndSettle();
    expect(find.text('Мастер переноса'), findsOneWidget);
    expect(find.text('Открыть перенос WhatsApp'), findsOneWidget);
    expect(find.textContaining('ChatMove не читает и не передаёт ваши сообщения'), findsOneWidget);
  });

  testWidgets('assistant offers Android setup for iPhone to Android', (tester) async {
    await tester.pumpWidget(const ChatMoveApp());
    await tester.tap(find.text('iPhone → Android'));
    await tester.pumpAndSettle();
    const labels = [
      'WhatsApp обновлён на обоих телефонах.',
      'На обоих устройствах будет использоваться один номер.',
      'Оба телефона заряжены, Wi-Fi включён.',
      'WhatsApp ещё не активирован на новом телефоне.',
      'Я не буду стирать старый телефон до проверки чатов.',
    ];
    for (final label in labels) {
      await tester.scrollUntilVisible(
        find.text(label), 250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    await tester.scrollUntilVisible(
      find.text('Запустить мастер переноса'), 250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Запустить мастер переноса'));
    await tester.pumpAndSettle();
    expect(find.text('Подготовка Android'), findsOneWidget);
    expect(find.text('iPhone → Android'), findsWidgets);
  });

}
