# BPMail Security Model

## Trust boundaries

1. Android device
2. BPMail application sandbox
3. Android Keystore / protected credential mechanisms used by dependencies
4. TLS transport
5. mail.bpm.ba
6. BPM mail account
7. remote message content and attachments

## Sensitive data

- mailbox credentials
- messages
- attachments
- contacts
- addresses
- signing keys
- authentication tokens
- account configuration

## Security rules

BPMail source must never contain live account passwords.

Release signing keys must never be committed.

Message content and email addresses must not be introduced into diagnostic
logging by BPM-specific code.

Remote message bodies, HTML, URLs and attachments are untrusted input.

BPM account transport must remain TLS protected.

OAuth credentials belonging to upstream applications must not be reused.

Android application backup of private BPMail data is disabled.

## Human verification required

Before a public or enterprise production release:

- manual account login test;
- receive test;
- send test;
- attachment receive/send test;
- offline/online transition test;
- notification test;
- accessibility test;
- malicious HTML/message rendering test;
- certificate failure test;
- update-over-existing-installation test;
- backup/restore behavior review;
- independent mobile security assessment for high-assurance deployment.
