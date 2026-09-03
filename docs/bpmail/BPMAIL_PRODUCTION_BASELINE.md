# BPMail Production Baseline

## Product

Name: BPMail
Package: ba.bpm.bpmail

Mission:
Privacy-focused Android mail client for BPM-controlled mail accounts.

## Architecture

BPMail retains the mature Thunderbird/K-9 mail engine while maintaining
a distinct BPM application identity, provisioning layer, signing identity,
visual system and release lifecycle.

## Security baseline

Primary reference:
OWASP Mobile Application Security Verification Standard (MASVS).

Control families:

- MASVS-STORAGE
- MASVS-CRYPTO
- MASVS-AUTH
- MASVS-NETWORK
- MASVS-PLATFORM
- MASVS-CODE
- MASVS-RESILIENCE
- MASVS-PRIVACY

BPMail requirements:

1. No credentials, passwords, private keys or tokens in source code.
2. No telemetry, advertising or behavioral tracking added by BPMail.
3. Sensitive app-private data is excluded from Android application backup.
4. BPM release signing keys remain outside the repository.
5. Upstream OAuth client registrations are not reused.
6. BPM-owned mail provisioning requires encrypted transport.
7. Release artifacts are signed, hashed and tied to a Git commit.
8. External input is treated as untrusted.
9. Licenses and upstream NOTICE material remain preserved.
10. Security claims require test evidence; build success alone is not
    considered security certification.

## Network baseline

BPM domain:
bpm.ba

Mail host:
mail.bpm.ba

IMAP:
993 / TLS

Message submission:
465 / TLS

Username:
full email address

Passwords:
never embedded in application source.

## Accessibility baseline

Reference:
Android Core App Quality and WCAG 2.2 principles applied to mobile UI.

Targets:

- minimum 48 dp interactive touch targets;
- text contrast target at least 4.5:1 for ordinary text;
- large text / graphical contrast target at least 3:1;
- meaningful content descriptions for non-text interactive elements;
- UI must not rely on color as the only information channel;
- text scaling must not destroy core functionality.

BPMail core palette:

BLACK       #000000
NEON GREEN  #8CFF00
WHITE       #FFFFFF
SECONDARY   #B9C4B9

Account-specific colors may remain as a secondary account-identification
signal because account name and address are also shown.

## Privacy baseline

BPMail does not intentionally introduce:

- analytics;
- advertising;
- behavioral tracking;
- third-party profiling;
- password logging;
- message-content logging.

User credentials must remain in Android app-private storage and must not be
copied to Downloads, source control, CI logs or documentation.

## Release baseline

Every production release must have:

- immutable source commit;
- application version and version code;
- successful Android build;
- successful signed release build;
- SHA-256 artifact digest;
- release signing identity;
- evidence record;
- Git tag.

## Compliance statement

This document defines an engineering baseline.

It does not by itself constitute independent certification against
OWASP MASVS, WCAG, ISO, GDPR, NIS2 or another regulatory framework.

Formal conformity requires the applicable verification, testing,
documentation and organizational controls.
