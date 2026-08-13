# BPMail

BPMail is a privacy-focused Android email client for BPM accounts.

## Initial server profile

- Domain: bpm.ba
- IMAP server: mail.bpm.ba
- IMAP port: 993
- IMAP security: SSL/TLS
- SMTP server: mail.bpm.ba
- SMTP port: 465
- SMTP security: SSL/TLS
- Authentication: Full email address and password
- IMAP path prefix: INBOX

## Security principles

- No passwords stored in source code.
- No passwords committed to Git.
- No passwords embedded in APK resources.
- Account secrets remain in protected application storage.
- TLS is required for incoming and outgoing connections.
