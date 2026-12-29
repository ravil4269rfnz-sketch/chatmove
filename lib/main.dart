import 'dart:io';

import 'package:flutter/material.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:disk_space_plus/disk_space_plus.dart';
import 'package:url_launcher/url_launcher.dart';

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

enum MoveDirection { androidToIphone, iphoneToAndroid }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Detect the phone running ChatMove and preselect the matching source direction.
    if (Platform.isAndroid) {
      direction = MoveDirection.androidToIphone;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkDevice();
      });
    } else if (Platform.isIOS) {
      direction = MoveDirection.iphoneToAndroid;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkDevice();
      });
    }
  }

  void _selectDirection(MoveDirection next) {
    if (direction == next) return;
    setState(() {
      direction = next;
      for (var i = 0; i < preparationChecks.length; i++) {
        preparationChecks[i] = false;
      }
    });
  }
  bool english = false;
  MoveDirection direction = MoveDirection.androidToIphone;
  bool businessAccount = false;
  String androidVersion = '10+';
  String iosVersion = '15.5+';
  String diagnosticIssue = 'qr';
  bool checkingDevice = false;
  String? detectedModel;
  String? detectedOs;
  double? freeStorageMb;
  String? deviceCheckError;
  final List<bool> preparationChecks = [false, false, false, false, false];

  String t(String ru, String en) => english ? en : ru;

  String diagnosticAdvice() {
    switch (diagnosticIssue) {
      case 'qr':
        return t(
          'Проверьте, что оба телефона разблокированы, находятся рядом и подключены к одной сети Wi-Fi. Откройте QR-сканер именно внутри WhatsApp на исходном телефоне. Если код не считывается, увеличьте яркость экрана с кодом и обновите WhatsApp на обоих устройствах.',
          'Keep both phones unlocked and nearby, with Wi-Fi enabled. Scan using the scanner inside WhatsApp on the source phone. If it will not scan, increase the QR screen brightness and update WhatsApp on both devices.');
      case 'connection':
        return t(
          'Отключите VPN и режим энергосбережения, временно выключите мобильную точку доступа и держите телефоны рядом. Проверьте Wi-Fi и кабель/переходник, если перенос идёт по кабелю. Не закрывайте WhatsApp во время передачи.',
          'Turn off VPN and battery saver, temporarily disable mobile hotspot, and keep the phones close. Check Wi-Fi and the cable/adapter if transferring by cable. Keep WhatsApp open during transfer.');
      case 'stuck':
        return t(
          'Не прерывайте процесс сразу: оставьте оба телефона разблокированными и подключёнными к питанию. Если прогресс не меняется длительное время, запишите текст ошибки, проверьте свободное место на новом устройстве и перезапустите только после того, как убедитесь, что исходные чаты остались на старом телефоне.',
          'Do not interrupt immediately: keep both phones unlocked and charging. If progress remains unchanged for a long time, note the error, check free storage on the destination phone, and restart only after confirming the original chats are still on the old phone.');
      case 'missing':
        return t(
          'Не удаляйте WhatsApp со старого телефона и не сбрасывайте его. Убедитесь, что на новом устройстве активирован тот же номер и что мастер переноса завершился. Проверьте архивированные чаты и медиа. Если чатов нет, сохраните старый телефон без изменений и обратитесь к официальной поддержке WhatsApp.',
          'Do not uninstall WhatsApp from the old phone or reset it. Confirm the same number is active on the new device and that the migration wizard finished. Check archived chats and media. If chats are still missing, leave the old phone unchanged and contact WhatsApp support.');
      case 'cable':
        return t(
          'Проверьте, поддерживает ли кабель передачу данных, а не только зарядку. Подключите кабель напрямую без USB-хаба, разблокируйте iPhone и нажмите «Доверять», если появится запрос. Попробуйте другой совместимый кабель или адаптер.',
          'Make sure the cable supports data, not charging only. Connect directly without a USB hub, unlock the iPhone, and tap Trust if prompted. Try another compatible cable or adapter.');
      default:
        return t(
          'Проверьте официальные требования WhatsApp для выбранного направления и версии ОС. Не выполняйте сброс устройства ради эксперимента. Сначала сохраните важные данные и убедитесь, что есть доступ к исходным чатам.',
          'Check WhatsApp official requirements for your transfer direction and OS versions. Do not factory-reset a device just to experiment. Back up important data and make sure the original chats remain accessible.');
    }
  }




  Future<void> _checkDevice() async {
    setState(() {
      checkingDevice = true;
      deviceCheckError = null;
    });
    try {
      final info = DeviceInfoPlugin();
      String model;
      String os;
      if (Platform.isAndroid) {
        final android = await info.androidInfo;
        model = '${android.manufacturer} ${android.model}'.trim();
        os = 'Android ${android.version.release} (API ${android.version.sdkInt})';
      } else if (Platform.isIOS) {
        final ios = await info.iosInfo;
        model = '${ios.name} (${ios.utsname.machine})';
        os = 'iOS ${ios.systemVersion}';
      } else {
        model = t('Неизвестное устройство', 'Unknown device');
        os = Platform.operatingSystemVersion;
      }
      double? freeMb;
      try {
        freeMb = await DiskSpacePlus().getFreeDiskSpace;
      } catch (_) {
        // Storage information is optional; device details can still be shown.
      }
      if (!mounted) return;
      setState(() {
        detectedModel = model;
        detectedOs = os;
        freeStorageMb = freeMb;
        checkingDevice = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        deviceCheckError = t(
          'Не удалось получить данные устройства. Проверьте разрешения системы и повторите попытку.',
          'Could not read device information. Check system permissions and try again.',
        );
        checkingDevice = false;
      });
    }
  }

  String _formatStorage(double? mb) {
    if (mb == null || !mb.isFinite || mb < 0) {
      return t('Недоступно', 'Unavailable');
    }
    if (mb >= 1024) return '${(mb / 1024).toStringAsFixed(1)} GB';
    return '${mb.toStringAsFixed(0)} MB';
  }

  int get completedPreparation => preparationChecks.where((done) => done).length;

  bool get osSupported => iosVersion == '15.5+' &&
      (direction == MoveDirection.androidToIphone
          ? androidVersion == '10+'
          : androidVersion != 'Below 6');

  Future<void> _openOfficialGuide() async {
    final uri = Uri.parse(direction == MoveDirection.androidToIphone
        ? 'https://faq.whatsapp.com/686469079565350/'
        : 'https://faq.whatsapp.com/1295296267926284/');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t(
          'Не удалось открыть инструкцию. Проверьте подключение к интернету.',
          'Could not open the guide. Check your internet connection.',
        ))),
      );
    }
  }

  Future<void> _startGuidedTransfer() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF151F1B),
        title: Text(t('Мастер переноса', 'Transfer assistant')),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(t(
                  direction == MoveDirection.androidToIphone
                      ? 'Android → iPhone'
                      : 'iPhone → Android',
                  direction == MoveDirection.androidToIphone
                      ? 'Android → iPhone'
                      : 'iPhone → Android',
                ), style: const TextStyle(
                  color: Color(0xFF63E7AD), fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text(t(
                  'Перед запуском убедитесь, что выполнены все 5 проверок. Ниже — порядок действий для выбранного направления.',
                  'Before starting, make sure all 5 safety checks are complete. These are the steps for the selected direction.',
                )),
                const SizedBox(height: 12),
                ...steps.asMap().entries.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 11,
                        backgroundColor: const Color(0xFF1B7952),
                        child: Text('${entry.key + 1}',
                          style: const TextStyle(fontSize: 11)),
                      ),
                      const SizedBox(width: 9),
                      Expanded(child: Text(entry.value,
                        style: const TextStyle(fontSize: 13, height: 1.4))),
                    ],
                  ),
                )),
                const SizedBox(height: 4),
                Text(t(
                  'ChatMove не читает и не передаёт ваши сообщения. Перенос выполняется самим WhatsApp и системным мастером телефона. Не отключайте старое устройство до проверки чатов.',
                  'ChatMove does not read or upload your messages. WhatsApp and the phone setup wizard perform the migration. Keep the old phone until you verify your chats.',
                ), style: const TextStyle(
                  color: Color(0xFFFFDDA8), fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(t('Закрыть', 'Close')),
          ),
          if (direction == MoveDirection.iphoneToAndroid)
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _openAndroidSetupGuide();
              },
              child: Text(t('Подготовка Android', 'Android setup')),
            ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _openOfficialGuide();
            },
            child: Text(t('Открыть перенос WhatsApp', 'Open WhatsApp transfer')),
          ),
        ],
      ),
    );
  }

  Future<void> _openAndroidSetupGuide() async {
    final uri = Uri.parse('https://support.google.com/android/answer/14669513');
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t(
          'Не удалось открыть инструкцию Android. Проверьте подключение к интернету.',
          'Could not open the Android guide. Check your internet connection.',
        ))),
      );
    }
  }

  List<String> get steps {
    if (direction == MoveDirection.androidToIphone) {
      return [
        t('На Android откройте WhatsApp → Настройки → Чаты → Перенос чатов → Перенести на iPhone.',
          'On Android, open WhatsApp → Settings → Chats → Transfer chats → Transfer to iPhone.'),
        t('Нажмите «Начать» и дождитесь подготовки переписок.',
          'Tap Start and wait while WhatsApp prepares your chats.'),
        t('На iPhone установите WhatsApp и подтвердите тот же номер телефона.',
          'Install WhatsApp on iPhone and verify the same phone number.'),
        t('Отсканируйте QR-код камерой внутри WhatsApp на iPhone и разрешите подключение.',
          'Scan the QR code using the camera inside WhatsApp on iPhone and allow the connection.'),
        t('Держите оба телефона рядом, разблокированными и подключёнными к питанию до завершения.',
          'Keep both phones nearby, unlocked and charging until the transfer finishes.'),
      ];
    }
    return [
      t('Перенос обычно запускается во время первоначальной настройки нового Android. Не сбрасывайте уже используемый телефон, пока не сохраните его данные.',
        'Transfer is usually started while setting up a new Android phone. Do not reset a phone already in use until its data is backed up.'),
      t('Подключите iPhone к Android кабелем, если мастер настройки это предлагает. На iPhone нажмите «Доверять» и выберите перенос приложений/данных.',
        'Connect the iPhone to Android with a cable when the setup wizard asks. Tap Trust on iPhone and choose to copy apps/data.'),
      t('На iPhone откройте WhatsApp → Настройки → Чаты → Перенос истории чатов → Перенести на Android и нажмите «Продолжить».',
        'On iPhone, open WhatsApp → Settings → Chats → Transfer chat history → Transfer to Android, then tap Continue.'),
      t('Отсканируйте камерой iPhone QR-код, показанный на Android, и следуйте подсказкам WhatsApp или мастера переноса.',
        'Use the iPhone camera to scan the QR code shown on Android, then follow WhatsApp or the transfer wizard prompts.'),
      t('Завершите перенос до активации WhatsApp на новом Android. Используйте тот же номер и не удаляйте данные со старого iPhone, пока не проверите чаты.',
        'Finish the transfer before activating WhatsApp on the new Android. Use the same number and keep the old iPhone data until chats are verified.'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final canProceed = osSupported && !businessAccount;
    final canStartTransfer = canProceed && completedPreparation == 5;
    return Scaffold(
      appBar: AppBar(
        title: const Text('ChatMove', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: .3)),
        actions: [
          TextButton(
            onPressed: () => setState(() => english = !english),
            child: Text(english ? 'EN' : 'RU', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF123D2E), Color(0xFF10221C)]),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFF23664B)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.swap_horiz_rounded, color: Color(0xFF55E6A8), size: 42),
                const SizedBox(height: 18),
                Text(t('Твои чаты.\nНа новом телефоне.', 'Your chats.\nOn your new phone.'),
                    style: const TextStyle(fontSize: 30, height: 1.12, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Text(t('Пошагово подготовим безопасный перенос WhatsApp между Android и iPhone.',
                    'Prepare your WhatsApp move between Android and iPhone, step by step.'),
                    style: TextStyle(color: Colors.white.withValues(alpha: .78), fontSize: 15, height: 1.45)),
              ]),
            ),
            const SizedBox(height: 24),
            _section(t('НАПРАВЛЕНИЕ ПЕРЕНОСА', 'TRANSFER DIRECTION')),
            const SizedBox(height: 12),
            _DirectionCard(
              title: 'Android → iPhone',
              subtitle: t('Со старого Android на iPhone', 'From your old Android to iPhone'),
              icon: Icons.phone_android,
              selected: direction == MoveDirection.androidToIphone,
              onTap: () => _selectDirection(MoveDirection.androidToIphone),
            ),
            const SizedBox(height: 10),
            _DirectionCard(
              title: 'iPhone → Android',
              subtitle: t('С iPhone на новый Android', 'From iPhone to your new Android'),
              icon: Icons.phone_iphone,
              selected: direction == MoveDirection.iphoneToAndroid,
              onTap: () => _selectDirection(MoveDirection.iphoneToAndroid),
            ),
            const SizedBox(height: 24),
            _section(t('ПРОВЕРКА СОВМЕСТИМОСТИ', 'COMPATIBILITY CHECK')),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: _panel(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('Версия Android', 'Android version'), style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: androidVersion,
                  decoration: _inputDecoration(),
                  items: [
                    DropdownMenuItem(value: '10+', child: Text(t('Android 10 или новее', 'Android 10 or later'))),
                    DropdownMenuItem(value: '6+', child: Text(t('Android 6–9', 'Android 6–9'))),
                    DropdownMenuItem(value: 'Below 6', child: Text(t('Ниже Android 6', 'Below Android 6'))),
                  ],
                  onChanged: (v) => setState(() => androidVersion = v ?? androidVersion),
                ),
                const SizedBox(height: 14),
                Text(t('Версия iOS на iPhone', 'iOS version on the iPhone'), style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: iosVersion,
                  decoration: _inputDecoration(),
                  items: [
                    DropdownMenuItem(value: '15.5+', child: Text(t('iOS 15.5 или новее', 'iOS 15.5 or later'))),
                    DropdownMenuItem(value: 'Below 15.5', child: Text(t('Ниже iOS 15.5', 'Below iOS 15.5'))),
                  ],
                  onChanged: (v) => setState(() => iosVersion = v ?? iosVersion),
                ),
                const Divider(height: 26, color: Color(0xFF304238)),
                Material(
                  color: const Color(0xFF151F1B),
                  borderRadius: BorderRadius.circular(12),
                  child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: businessAccount,
                  onChanged: (v) => setState(() => businessAccount = v),
                  activeThumbColor: const Color(0xFF55E6A8),
                  title: Text(t('Использую WhatsApp Business', 'I use WhatsApp Business')),
                  subtitle: Text(t('Перенос между Android и iPhone сейчас не поддерживается.',
                      'Cross-platform chat migration is currently not supported.'),
                      style: const TextStyle(fontSize: 12, color: Colors.white54)),
                  ),
                ),
                const SizedBox(height: 8),
                _CompatibilityStatus(
                  supported: canProceed,
                  text: businessAccount
                      ? t('Этот сценарий пока не поддерживается для WhatsApp Business.',
                          'This scenario is not currently supported for WhatsApp Business.')
                      : osSupported
                          ? t('Базовые требования ОС соблюдены. Проверьте дополнительные условия ниже.',
                              'Basic OS requirements are met. Check the additional requirements below.')
                          : t('Версии ОС ниже минимальных требований для этого направления.',
                              'The selected OS versions are below the minimum requirements for this direction.'),
                ),
              ]),
            ),
            const SizedBox(height: 24),
            _section(t('ДАННЫЕ ЭТОГО ТЕЛЕФОНА', 'THIS PHONE')),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: _panel(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('Определим модель, систему и свободное место.', 'Identify the model, operating system and available storage.'),
                  style: const TextStyle(fontSize: 13, height: 1.4, color: Colors.white70)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: checkingDevice ? null : _checkDevice,
                    icon: checkingDevice
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.phone_android_rounded),
                    label: Text(checkingDevice
                        ? t('Проверяем телефон…', 'Checking phone…')
                        : t('Проверить этот телефон', 'Check this phone')),
                  ),
                ),
                if (detectedModel != null || deviceCheckError != null) ...[
                  const Divider(height: 22, color: Color(0xFF304238)),
                  if (deviceCheckError != null)
                    Text(deviceCheckError!, style: const TextStyle(color: Color(0xFFFFDDA8), fontSize: 12))
                  else ...[
                    _deviceInfoRow(t('Модель', 'Model'), detectedModel!),
                    const SizedBox(height: 8),
                    _deviceInfoRow(t('Операционная система', 'Operating system'), detectedOs ?? '—'),
                    const SizedBox(height: 8),
                    _deviceInfoRow(t('Свободное место', 'Free storage'), _formatStorage(freeStorageMb)),
                    const SizedBox(height: 10),
                    Text(t(
                      'Это сведения только об этом телефоне. ChatMove не может автоматически проверить второй телефон или точный объём данных WhatsApp. Перед переносом убедитесь, что на новом устройстве достаточно места.',
                      'These details describe this phone only. ChatMove cannot automatically inspect the other phone or the exact size of WhatsApp data. Make sure the destination device has enough free space before migrating.',
                    ), style: const TextStyle(color: Colors.white54, fontSize: 11, height: 1.4)),
                  ],
                ],
              ]),
            ),
            const SizedBox(height: 24),
            _section(t('ПОДГОТОВЬТЕ ТЕЛЕФОНЫ', 'BEFORE YOU START')),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: _panel(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(t('Готовность', 'Readiness'),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('$completedPreparation/5',
                    style: const TextStyle(color: Color(0xFF63E7AD), fontWeight: FontWeight.bold)),
                ]),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: completedPreparation / 5,
                    minHeight: 7,
                    backgroundColor: const Color(0xFF29362F),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF35D695)),
                  ),
                ),
                const SizedBox(height: 8),
                _PreparationCheck(
                  value: preparationChecks[0],
                  text: t('WhatsApp обновлён на обоих телефонах.',
                    'WhatsApp is updated on both phones.'),
                  onChanged: (v) => setState(() => preparationChecks[0] = v),
                ),
                _PreparationCheck(
                  value: preparationChecks[1],
                  text: t('На обоих устройствах будет использоваться один номер.',
                    'The same phone number will be used on both devices.'),
                  onChanged: (v) => setState(() => preparationChecks[1] = v),
                ),
                _PreparationCheck(
                  value: preparationChecks[2],
                  text: t('Оба телефона заряжены, Wi-Fi включён.',
                    'Both phones are charged and Wi-Fi is on.'),
                  onChanged: (v) => setState(() => preparationChecks[2] = v),
                ),
                _PreparationCheck(
                  value: preparationChecks[3],
                  text: t('WhatsApp ещё не активирован на новом телефоне.',
                    'WhatsApp has not been activated on the new phone yet.'),
                  onChanged: (v) => setState(() => preparationChecks[3] = v),
                ),
                _PreparationCheck(
                  value: preparationChecks[4],
                  text: t('Я не буду стирать старый телефон до проверки чатов.',
                    'I will not erase the old phone before checking my chats.'),
                  onChanged: (v) => setState(() => preparationChecks[4] = v),
                ),
                if (completedPreparation == 5)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(children: [
                      const Icon(Icons.verified_rounded, color: Color(0xFF63E7AD), size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(t('Все 5 проверок пройдены. Можно начинать перенос.',
                        'All 5 checks are complete. You can start the transfer.'),
                        style: const TextStyle(color: Color(0xFF9CECC4), fontSize: 12))),
                    ]),
                  ),
              ]),
            ),
            const SizedBox(height: 24),
            _section(t('ПОШАГОВЫЙ ПЕРЕНОС', 'TRANSFER STEPS')),
            const SizedBox(height: 12),
            if (canProceed)
              ...steps.asMap().entries.map((e) => _ChecklistTile(number: e.key + 1, text: e.value))
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: _panel(),
                child: Text(t('Сначала устраните проблему совместимости. Не сбрасывайте телефон и не удаляйте WhatsApp ради проверки.',
                    'Resolve the compatibility issue first. Do not reset your phone or uninstall WhatsApp just to test.'),
                    style: const TextStyle(height: 1.45)),
              ),
            const SizedBox(height: 24),
            _section(t('ДИАГНОСТИКА ПРОБЛЕМ', 'TRANSFER TROUBLESHOOTING')),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: _panel(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('Что пошло не так?', 'What went wrong?'),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: diagnosticIssue,
                  isExpanded: true,
                  decoration: _inputDecoration(),
                  items: [
                    DropdownMenuItem(value: 'qr', child: Text(t('QR-код не сканируется', 'QR code will not scan'))),
                    DropdownMenuItem(value: 'connection', child: Text(t('Телефоны не соединяются', 'Phones will not connect'))),
                    DropdownMenuItem(value: 'stuck', child: Text(t('Перенос завис или остановился', 'Transfer is stuck or stopped'))),
                    DropdownMenuItem(value: 'missing', child: Text(t('После переноса нет чатов', 'Chats are missing after transfer'))),
                    DropdownMenuItem(value: 'cable', child: Text(t('Не работает кабель или подключение', 'Cable or wired connection issue'))),
                    DropdownMenuItem(value: 'unsupported', child: Text(t('Устройство не поддерживается', 'Device is not supported'))),
                  ],
                  onChanged: (value) => setState(() => diagnosticIssue = value ?? diagnosticIssue),
                ),
                const SizedBox(height: 14),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.lightbulb_outline_rounded, color: Color(0xFF63E7AD)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(diagnosticAdvice(),
                    style: const TextStyle(fontSize: 13, height: 1.5))),
                ]),
              ]),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: canStartTransfer ? _startGuidedTransfer : null,
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(t(
                  'Запустить мастер переноса',
                  'Launch transfer assistant',
                )),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF1B7952),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            if (canProceed && !canStartTransfer)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(t(
                  'Чтобы не потерять переписку, отметьте все 5 пунктов. Если WhatsApp уже активирован на новом телефоне, сначала проверьте резервную копию и не удаляйте данные без уверенности.',
                  'To protect your chats, complete all 5 checks. If WhatsApp is already active on the new phone, verify your backup first and do not delete data unless you are sure.'),
                  style: const TextStyle(color: Color(0xFFFFDDA8), fontSize: 12, height: 1.4)),
              ),
            if (direction == MoveDirection.iphoneToAndroid) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: canStartTransfer ? _openAndroidSetupGuide : null,
                  icon: const Icon(Icons.phone_android_rounded),
                  label: Text(t(
                    'Инструкция Google Android Switch / Samsung Smart Switch',
                    'Google Android Switch / Samsung Smart Switch guide',
                  )),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF9CECC4),
                    side: const BorderSide(color: Color(0xFF356B52)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: const Color(0xFF332817), borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF70532A))),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFFFFC66D)),
                const SizedBox(width: 10),
                Expanded(child: Text(t(
                  'Важно: ChatMove помогает пройти официальный процесс, но не может самостоятельно импортировать переписки. Перенос выполняет WhatsApp и системный мастер телефона. Не стирайте старый телефон, пока не проверите чаты.',
                  'Important: ChatMove guides you through the official process but cannot import chats itself. WhatsApp and the phone setup wizard perform the migration. Do not erase your old phone until chats are verified.'),
                  style: const TextStyle(fontSize: 12, height: 1.5, color: Color(0xFFFFDDA8)))),
              ]),
            ),
            const SizedBox(height: 18),
            Center(child: Text(t('CHATMOVE • КОНФИДЕНЦИАЛЬНОСТЬ ПРЕЖДЕ ВСЕГО',
              'CHATMOVE • PRIVACY BY DESIGN'),
              style: const TextStyle(color: Colors.white30, fontSize: 10, letterSpacing: 1.1))),
          ],
        ),
      ),
    );
  }


  Widget _deviceInfoRow(String label, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(width: 132, child: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12))),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
    ],
  );

  Widget _section(String text) => Text(text,
      style: const TextStyle(fontSize: 12, letterSpacing: 1.2, color: Colors.white60, fontWeight: FontWeight.bold));

  BoxDecoration _panel() => BoxDecoration(
    color: const Color(0xFF151F1B), borderRadius: BorderRadius.circular(18),
    border: Border.all(color: const Color(0xFF263B32)),
  );

  InputDecoration _inputDecoration() => InputDecoration(
    filled: true, fillColor: const Color(0xFF0D1712),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF304238))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF304238))),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
  );
}

class _PreparationCheck extends StatelessWidget {
  final bool value;
  final String text;
  final ValueChanged<bool> onChanged;
  const _PreparationCheck({
    required this.value,
    required this.text,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF151F1B),
    child: CheckboxListTile(
      value: value,
      onChanged: (next) => onChanged(next ?? false),
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: const Color(0xFF1B7952),
      dense: true,
      title: Text(text, style: const TextStyle(fontSize: 13, height: 1.35)),
    ),
  );
}

class _CompatibilityStatus extends StatelessWidget {
  final bool supported;
  final String text;
  const _CompatibilityStatus({required this.supported, required this.text});
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(supported ? Icons.check_circle : Icons.error_outline,
      color: supported ? const Color(0xFF55E6A8) : const Color(0xFFFFC66D)),
    const SizedBox(width: 9),
    Expanded(child: Text(text, style: TextStyle(
      color: supported ? const Color(0xFF9CECC4) : const Color(0xFFFFDDA8),
      fontSize: 12, height: 1.4))),
  ]);
}

class _ChecklistTile extends StatelessWidget {
  final int number;
  final String text;
  const _ChecklistTile({required this.number, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF151F1B), borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF263B32))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(radius: 13, backgroundColor: const Color(0xFF1B7952),
          child: Text('$number', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
        const SizedBox(width: 11),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13, height: 1.45))),
      ]),
    ),
  );
}

class _DirectionCard extends StatelessWidget {
  final String title, subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _DirectionCard({required this.title, required this.subtitle, required this.icon,
    required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(18), onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: selected ? const Color(0xFF173B2C) : const Color(0xFF141C19),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: selected ? const Color(0xFF35D695) : const Color(0xFF29362F), width: selected ? 1.5 : 1)),
      child: Row(children: [
        Container(width: 46, height: 46, decoration: BoxDecoration(color: const Color(0xFF20372C),
          borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: const Color(0xFF63E7AD))),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 3),
          Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ])),
        Icon(selected ? Icons.check_circle : Icons.chevron_right,
          color: selected ? const Color(0xFF63E7AD) : Colors.white38),
      ]),
    ),
  );
}
