# Official WhatsApp cross-platform migration support

Last checked: 2026-12-29. Requirements and device setup flows can change; re-check the linked official sources before each release.

## Android → iPhone

WhatsApp's current direct-transfer guide specifies:
- Android 10 or later and iOS 15.5 or later.
- Latest WhatsApp on both devices.
- Same phone number on both devices.
- WhatsApp must not already be registered on the destination iPhone before starting the transfer.
- Keep both phones nearby, powered, Wi-Fi enabled and on a stable connection; neither phone should host a hotspot.
- On Android: WhatsApp → Settings → Chats → Transfer chats → Transfer to iPhone.
- Prepare chats on Android, verify the same number on iPhone, scan the QR code using the camera inside WhatsApp on iPhone, then keep both devices unlocked and nearby until completion.

Apple's Move to iOS is another official route during initial iPhone setup or after factory reset. Do not reset an already-used iPhone just to try it without first backing up all data and confirming the user accepts data loss.

WhatsApp Business cross-platform transfer is currently not supported.

Official sources:
- WhatsApp: https://faq.whatsapp.com/686469079565350/
- Apple Move to iOS: https://support.apple.com/en-us/118670

## iPhone → Android

WhatsApp's direct-transfer guide specifies Android 6 or later, the latest WhatsApp on both phones, the same phone number, stable Wi-Fi, and keeping the old iPhone data until the transfer is confirmed.

Typical flow:
1. The destination Android must not already have WhatsApp activated for the new transfer.
2. Depending on the Android manufacturer and setup state, migration may need to happen during initial device setup or through Android Switch / Samsung Smart Switch. A cable connection is commonly required.
3. On iPhone: WhatsApp → Settings → Chats → Transfer chat history → Transfer to Android; tap Continue and keep the iPhone unlocked.
4. Follow the Android setup wizard. When the QR code appears, scan it with the iPhone camera and follow the WhatsApp prompts.
5. Complete the transfer before registering/using WhatsApp on the destination Android. Use the same phone number.
6. Verify chats and media on Android before deleting anything from the old iPhone.

Google notes that requirements vary by setup path and device. Its troubleshooting guidance for a failed iPhone-to-Android move specifies a new or factory-reset Android device with Android 10 or later and iOS 15.5 or later on the iPhone. A factory reset erases the destination phone, so ChatMove must never recommend it casually.

For Samsung devices, the setup route may use Smart Switch. For other Android devices, use the manufacturer's supported Android Switch / data-copy flow.

WhatsApp Business cross-platform transfer is currently not supported.

Official sources:
- WhatsApp: https://faq.whatsapp.com/1295296267926284/
- Google Android Switch: https://support.google.com/android/answer/14669513
- WhatsApp troubleshooting: https://faq.whatsapp.com/1066696467238362/

## What ChatMove detects automatically

When ChatMove starts on Android, it selects Android → iPhone; when it starts on iPhone, it selects iPhone → Android. It also starts a local device-information check for the phone running the app. The user can still change the direction manually. This does not detect or verify the second phone, WhatsApp account, target-device readiness, chat size, or transfer completion.

## Safety and limitations

- The transfer itself is performed by WhatsApp and the supported OS/device migration flow, not by ChatMove.
- Never factory-reset either phone or uninstall WhatsApp as a casual troubleshooting step.
- Never erase the source phone until the destination chats and important media have been checked.
- Chat histories cannot be merged; imported history can replace what is already on the destination.
- WhatsApp warns that unsupported third-party transfer apps may cause loss of chats.
- OS minimums are only baselines, not a guarantee for every device, manufacturer, region, account type or future WhatsApp release.
