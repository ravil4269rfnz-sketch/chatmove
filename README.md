# ChatMove

**Your chats. On your new phone.**  
A privacy-first, bilingual companion for moving WhatsApp chat history between Android and iPhone.

## Current status — guided migration companion

The Flutter app includes:
- Android → iPhone and iPhone → Android guided flows;
- automatic detection of the phone running ChatMove and preselection of the matching source direction;
- automatic opening of the local device check on launch (model, OS and available storage);
- Russian / English interface;
- OS compatibility baseline checks;
- official WhatsApp migration checklists;
- Google Android Switch / Samsung Smart Switch guidance for iPhone → Android;
- WhatsApp Business limitation warning;
- preparation checklist and safety reminders.

## Important: what ChatMove does — and does not do

ChatMove guides users through official migration flows. **It does not itself read, copy, decrypt, import, or upload WhatsApp chats.** WhatsApp's transfer process handles the actual migration.

WhatsApp does not provide a public third-party API for importing a complete chat history. WhatsApp also warns that unsupported third-party transfer apps may cause chat loss. ChatMove will therefore use documented OS/WhatsApp handoff flows only, not private database extraction or reverse engineering.

ChatMove will never ask for WhatsApp passwords or verification codes and will not store chat contents on a server.

## Official references

- [WhatsApp: Android → iPhone](https://faq.whatsapp.com/686469079565350/)
- [WhatsApp: iPhone → Android](https://faq.whatsapp.com/1295296267926284/)
- [Google: Transfer WhatsApp data to a new Android](https://support.google.com/android/answer/14669513)

See [docs/TRANSFER_SUPPORT.md](docs/TRANSFER_SUPPORT.md) for current requirements and caveats. Requirements may change and must be checked before every release.

## Run locally

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Roadmap

See [docs/ROADMAP.md](docs/ROADMAP.md).
