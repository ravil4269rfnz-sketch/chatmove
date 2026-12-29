# ChatMove roadmap

## Guided migration MVP
- [x] Flutter application shell
- [x] Android → iPhone and iPhone → Android direction selection
- [x] Russian/English UI
- [x] OS compatibility baseline
- [x] WhatsApp Business limitation warning
- [x] WhatsApp transfer checklists
- [x] Preparation checklist
- [x] Google Android Switch / Samsung Smart Switch guidance for iPhone → Android
- [ ] Device model and manufacturer-specific eligibility checks
- [ ] Troubleshooting decision tree for common QR, cable, Wi-Fi and registration issues
- [ ] Post-transfer verification checklist for chats, groups and media
- [ ] Validate both directions on physical devices and current WhatsApp releases

## Product boundary and technical feasibility

WhatsApp performs the actual cross-platform chat migration. Its public help material describes user-initiated transfer flows, but no public third-party API for importing a complete WhatsApp chat history is documented. WhatsApp warns that unsupported third-party transfer apps may cause chat loss.

Therefore ChatMove will not:
- extract or decrypt WhatsApp private databases;
- imitate WhatsApp's private migration protocol;
- request WhatsApp passwords or verification codes;
- upload chat contents or backups to a server;
- claim that a transfer succeeded unless the user confirms it on the destination device.

The realistic product direction is a privacy-first migration assistant: compatibility checks, OS handoff guidance, launching official instructions, troubleshooting, and post-transfer verification. Any future direct integration must use a documented, authorized API or OS capability.

## Next milestones

1. Improve device-specific compatibility checks and explain when Android setup / cable / factory-reset conditions apply.
2. Add a guided troubleshooting flow that never recommends destructive steps without explicit backup and data-loss warnings.
3. Add a post-transfer verification flow so users confirm chats and media on the destination phone before erasing the source.
4. Validate the full official flows on real Android and iPhone devices.
5. Prepare signed Android release builds and iOS build configuration.

## Non-negotiable privacy and safety rules

- No server-side storage of chat contents or backups.
- Never request WhatsApp passwords or verification codes.
- Never tell users to reset a device without a prominent data-loss warning.
- Do not claim support for WhatsApp Business cross-platform migration while WhatsApp says it is unsupported.
- Use documented APIs and official WhatsApp / OS transfer mechanisms only.
