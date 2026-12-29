# ChatMove

**Your chats. On your new phone.**  
A privacy-first companion for preparing WhatsApp migration between Android and iPhone in both directions.

## Project status — v0.1 foundation

This repository contains the first Flutter application shell:
- dark, premium mobile UI;
- Android → iPhone and iPhone → Android direction selection;
- guided migration checklist;
- clear privacy and capability notice;
- no collection or upload of chat content.

## Important technical boundary

WhatsApp chat databases are protected by the operating system and WhatsApp. A third-party app cannot simply read WhatsApp's private database on iOS or Android, nor promise a complete cross-platform import through an undocumented interface.

ChatMove must use supported, user-authorized migration/export mechanisms. The app must never ask users to share WhatsApp passwords, verification codes, or unencrypted chat backups with a server.

The first version is a migration companion, not an automatic chat importer. Before implementing any direct transfer feature, validate current official WhatsApp migration flows and platform APIs on real devices.

## Run locally

Install Flutter stable, then:

```bash
flutter pub get
flutter run
```

## Roadmap

1. Device and OS compatibility checks.
2. Official-flow guidance with version-specific instructions.
3. Local-only transfer session and QR pairing for app-owned metadata.
4. User-authorized media/export handling where platform rules permit.
5. Integrity checklist and post-transfer verification.
6. Android and iOS release builds.

Russian and English are planned. The current UI shell starts in Russian.
