# BPMail v0.7 Assurance

## Mission

BPMail v0.7 is an assurance phase.

The objective is not to add features before the existing product has
measurable security, privacy, transport, provenance, accessibility and
operational evidence.

The BPMail v0.6 signed APK remains the production baseline until a
specific remediation justifies a new binary.

## Assurance domains

### A. Source provenance

- immutable production source checkpoint
- signed release provenance
- clean Git history
- no signing keys committed
- no hardcoded credentials
- no upstream OAuth client identities

### B. Android application security

Reference model:

- OWASP MASVS
- OWASP MASTG
- OWASP MASWE
- Android security guidance

Controls include:

- private application storage
- backup behavior
- permissions
- exported components
- cleartext transport
- authentication configuration
- network trust boundaries
- sensitive-data handling
- dependency provenance

### C. Mail transport

Required BPM baseline:

- IMAP 993 over TLS
- SMTP submission 465 over TLS
- valid certificate chain
- hostname verification
- no plaintext downgrade in BPM provisioning

Reference:

RFC 8314

### D. Mail-domain security

Review:

- SPF
- DKIM
- DMARC
- MTA-STS
- SMTP TLS Reporting

References:

- RFC 7208
- RFC 6376
- RFC 7489
- RFC 8461
- RFC 8460

### E. Software supply chain

Evidence:

- Git commit
- release artifact hash
- GitHub SBOM when available
- dependency security state
- CI provenance
- release signing

### F. Accessibility

Reference:

- Android Core App Quality
- WCAG 2.2 principles for mobile applications

Existing v0.6 contrast gate remains part of the production baseline.

### G. Runtime validation

Manual runtime tests are required for:

- all BPM accounts preserved
- receive
- send
- reply
- attachment
- notification
- offline / online recovery
- TLS/certificate failure behavior
- update over installed version

## Assurance principle

A build passing is not equivalent to a security certification.

BPMail evidence distinguishes:

PASS
WARN / REVIEW
FAIL / REMEDIATION REQUIRED

No regulatory or independent-certification claim is made by this
engineering process.
