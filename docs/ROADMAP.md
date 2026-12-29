# ChatMove roadmap

## MVP foundation
- [x] Flutter application shell
- [x] Android → iPhone and iPhone → Android direction selection
- [x] Russian/English UI toggle with translated interface copy
- [x] User-selected OS compatibility baseline
- [x] WhatsApp Business limitation warning
- [x] Direction-specific official transfer checklists
- [ ] Device model and manufacturer-specific compatibility checks
- [ ] Automated widget tests and CI build
- [ ] Validate both flows on physical devices and current WhatsApp releases

## Product boundary
ChatMove is currently a guided migration companion. It does not access WhatsApp's private database and does not perform the migration itself. WhatsApp's official flow handles the actual transfer.

## Next milestones
1. Add device model / OS input and more precise eligibility checks.
2. Add official help links and localized troubleshooting.
3. Add pre-transfer safety checklist and post-transfer verification.
4. Evaluate only documented, user-authorized local features; do not upload chat content.
5. Set up Android release signing and CI builds; prepare iOS build configuration.

## Non-negotiable privacy rules
- No server-side storage of chat contents or backups.
- Never request WhatsApp passwords or verification codes.
- Never tell users to reset a device without a clear, explicit data-loss warning.
- Do not claim support for WhatsApp Business cross-platform migration.
- Use documented APIs and official WhatsApp transfer mechanisms only.
