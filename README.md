# ChatMove

**Your chats. On your new phone.**  
A privacy-first, bilingual guide for moving WhatsApp chat history between Android and iPhone.

## Current status — guided MVP

The Flutter app now includes:
- Android → iPhone and iPhone → Android flows;
- Russian / English interface toggle;
- user-selected Android OS compatibility check;
- direction-specific transfer steps based on WhatsApp Help Center guidance;
- WhatsApp Business limitation warning;
- safety reminders before and after migration.

## Important: what ChatMove does — and does not do

ChatMove currently guides the user through WhatsApp's official migration process. **It does not itself read, copy, import, or upload WhatsApp chats.**

WhatsApp protects its private data. ChatMove will not ask for WhatsApp passwords, verification codes, or chat backups. It will not store chat contents on a server.

Official migration requirements are documented in [docs/TRANSFER_SUPPORT.md](docs/TRANSFER_SUPPORT.md). Requirements may change and must be checked again before every release.

## Run locally

Install Flutter stable, then:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Roadmap

See [docs/ROADMAP.md](docs/ROADMAP.md) for the next milestones.
