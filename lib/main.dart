import 'package:flutter/material.dart';

void main() => runApp(const ChatMoveApp());

class ChatMoveApp extends StatelessWidget {
  const ChatMoveApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF19B77A);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ChatMove',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1210),
        colorScheme: ColorScheme.fromSeed(seedColor: green, brightness: Brightness.dark),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String language = 'Русский';
  String? direction;

  @override
  Widget build(BuildContext context) {
    final steps = direction == 'android'
        ? ['На Android откройте WhatsApp → Настройки → Чаты → Перенос чатов.',
           'На новом iPhone установите WhatsApp и начните настройку с тем же номером.',
           'Следуйте подсказкам официального переноса на экране iPhone.',
           'Не стирайте старый телефон, пока не проверите переписки и медиа.']
        : ['На Android установите WhatsApp и начните настройку с тем же номером.',
           'На iPhone откройте WhatsApp → Настройки → Чаты → Перенос чатов на Android (если доступно).',
           'Следуйте официальным подсказкам WhatsApp и Android.',
           'Проверьте чаты, фотографии и голосовые сообщения до очистки старого телефона.'];
    return Scaffold(
      appBar: AppBar(
        title: const Text('ChatMove', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: .3)),
        actions: [
          PopupMenuButton<String>(
            initialValue: language,
            onSelected: (v) => setState(() => language = v),
            itemBuilder: (_) => const [PopupMenuItem(value: 'Русский', child: Text('Русский')), PopupMenuItem(value: 'English', child: Text('English'))],
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Center(child: Text(language == 'Русский' ? 'RU' : 'EN'))),
          )
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF123D2E), Color(0xFF10221C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFF23664B)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.swap_horiz_rounded, color: Color(0xFF55E6A8), size: 42),
                const SizedBox(height: 18),
                const Text('Твои чаты.\nНа новом телефоне.', style: TextStyle(fontSize: 30, height: 1.12, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Text('Помогаем безопасно подготовить перенос WhatsApp между Android и iPhone.', style: TextStyle(color: Colors.white.withValues(alpha: .78), fontSize: 15, height: 1.45)),
              ]),
            ),
            const SizedBox(height: 24),
            const Text('ВЫБЕРИ НАПРАВЛЕНИЕ', style: TextStyle(fontSize: 12, letterSpacing: 1.3, color: Colors.white60, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _DirectionCard(title: 'Android → iPhone', subtitle: 'Перенос на iPhone', icon: Icons.phone_android, selected: direction == 'android', onTap: () => setState(() => direction = 'android')),
            const SizedBox(height: 10),
            _DirectionCard(title: 'iPhone → Android', subtitle: 'Перенос на Android', icon: Icons.phone_iphone, selected: direction == 'iphone', onTap: () => setState(() => direction = 'iphone')),
            if (direction != null) ...[
              const SizedBox(height: 24),
              const Text('ПЛАН ПЕРЕНОСА', style: TextStyle(fontSize: 12, letterSpacing: 1.3, color: Colors.white60, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...List.generate(steps.length, (i) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(color: const Color(0xFF151F1B), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF263B32))),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CircleAvatar(radius: 14, backgroundColor: const Color(0xFF1B7952), child: Text('${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                    const SizedBox(width: 12),
                    Expanded(child: Text(steps[i], style: const TextStyle(fontSize: 14, height: 1.4))),
                  ]),
                ),
              )),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFF332817), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF70532A))),
                child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.info_outline, color: Color(0xFFFFC66D)),
                  SizedBox(width: 10),
                  Expanded(child: Text('Важно: это первая версия помощника. Она не читает закрытые данные WhatsApp и пока не выполняет автоматический перенос. Перенос выполняется официальными средствами WhatsApp и системы.', style: TextStyle(fontSize: 12, height: 1.45, color: Color(0xFFFFDDA8)))),
                ]),
              ),
            ],
            const SizedBox(height: 22),
            const Center(child: Text('CHATMOVE • PRIVATE BY DESIGN', style: TextStyle(color: Colors.white30, fontSize: 10, letterSpacing: 1.4))),
          ],
        ),
      ),
    );
  }
}

class _DirectionCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _DirectionCard({required this.title, required this.subtitle, required this.icon, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF173B2C) : const Color(0xFF141C19),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? const Color(0xFF35D695) : const Color(0xFF29362F), width: selected ? 1.5 : 1),
      ),
      child: Row(children: [
        Container(width: 46, height: 46, decoration: BoxDecoration(color: const Color(0xFF20372C), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: const Color(0xFF63E7AD))),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12))])),
        Icon(selected ? Icons.check_circle : Icons.chevron_right, color: selected ? const Color(0xFF63E7AD) : Colors.white38),
      ]),
    ),
  );
}
