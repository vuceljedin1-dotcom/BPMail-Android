#!/data/data/com.termux/files/usr/bin/bash

set -u
set -o pipefail

export GH_PAGER=cat
export GIT_PAGER=cat
export PAGER=cat

cd "$(git rev-parse --show-toplevel)" || exit 1

PROD_BRANCH="bpmail-v0.6-production"
PROD_TAG="bpmail-v0.6-production-success"

REPO="$(
    gh repo view \
      --json nameWithOwner \
      --jq '.nameWithOwner' \
      2>/dev/null
)"

NOW="$(date -u +%Y%m%dT%H%M%SZ)"

OUT="$HOME/storage/shared/BPMail-v0.7-Assurance-$NOW"

mkdir -p "$OUT"

REPORT="$OUT/ASSURANCE_REPORT.md"
RAW="$OUT/raw"

mkdir -p "$RAW"

PASS_COUNT=0
WARN_COUNT=0
FAIL_COUNT=0

pass() {
    PASS_COUNT=$((PASS_COUNT + 1))
    printf -- "- ✅ PASS — %s\n" "$1" >> "$REPORT"
}

warn() {
    WARN_COUNT=$((WARN_COUNT + 1))
    printf -- "- ⚠️ REVIEW — %s\n" "$1" >> "$REPORT"
}

fail() {
    FAIL_COUNT=$((FAIL_COUNT + 1))
    printf -- "- ❌ FAIL — %s\n" "$1" >> "$REPORT"
}

section() {
    printf "\n## %s\n\n" "$1" >> "$REPORT"
}

{
echo "# BPMail v0.7 Assurance Report"
echo
echo "Generated UTC: $NOW"
echo
echo "Repository: $REPO"
echo
echo "Assurance branch: $(git branch --show-current)"
echo
echo "Assurance commit: $(git rev-parse HEAD)"
echo
echo "Production branch: $PROD_BRANCH"
echo
echo "Production tag: $PROD_TAG"
echo
echo "This is engineering evidence, not third-party certification."
} > "$REPORT"

# -------------------------------------------------
# SOURCE PROVENANCE
# -------------------------------------------------

section "1. Source provenance"

PROD_COMMIT="$(git rev-parse "$PROD_BRANCH" 2>/dev/null || true)"
TAG_COMMIT="$(git rev-parse "$PROD_TAG^{commit}" 2>/dev/null || true)"

echo "Production commit: $PROD_COMMIT" >> "$REPORT"
echo >> "$REPORT"
echo "Production tag commit: $TAG_COMMIT" >> "$REPORT"
echo >> "$REPORT"

if [ -n "$PROD_COMMIT" ] && \
   [ "$PROD_COMMIT" = "$TAG_COMMIT" ]; then
    pass "Production branch and production tag identify the same v0.6 source."
else
    fail "Production branch/tag provenance mismatch."
fi

if [ -n "$TAG_COMMIT" ] && \
   git merge-base --is-ancestor "$TAG_COMMIT" HEAD 2>/dev/null; then
    pass "v0.7 assurance branch descends from the locked v0.6 production source."
else
    fail "v0.7 branch ancestry from v0.6 production could not be proven."
fi

git log \
  --decorate \
  --oneline \
  -n 20 \
  > "$RAW/git-history.txt"

git status --porcelain \
  > "$RAW/git-working-tree.txt"

# -------------------------------------------------
# EXISTING PRODUCTION GATE
# -------------------------------------------------

section "2. BPMail production gate"

if bash scripts/bpmail-production-gate.sh \
    > "$RAW/production-gate.txt" 2>&1; then

    pass "BPMail v0.6 production gate passes on the assurance branch."

else

    fail "BPMail production gate failed."
fi

# -------------------------------------------------
# ARTIFACT PROVENANCE
# -------------------------------------------------

section "3. Signed APK provenance"

APK="$HOME/storage/shared/BPMail-v0.6-signed.apk"
EVIDENCE="$HOME/storage/shared/BPMail-v0.6-PRODUCTION-EVIDENCE.txt"

if [ -f "$APK" ]; then

    CURRENT_SHA="$(sha256sum "$APK" | awk '{print $1}')"

    echo "Current APK SHA-256:" >> "$REPORT"
    echo >> "$REPORT"
    echo "\`$CURRENT_SHA\`" >> "$REPORT"
    echo >> "$REPORT"

    if [ -f "$EVIDENCE" ]; then

        RECORDED_SHA="$(
            awk '
                /^SHA-256:$/ {
                    getline
                    gsub(/[[:space:]]/, "")
                    print
                    exit
                }
            ' "$EVIDENCE"
        )"

        if [ -n "$RECORDED_SHA" ] && \
           [ "$CURRENT_SHA" = "$RECORDED_SHA" ]; then

            pass "v0.6 APK SHA-256 matches its production evidence record."

        else

            fail "v0.6 APK hash does not match the recorded production evidence."
        fi

    else
        warn "v0.6 production evidence file is not present on the device."
    fi

else
    warn "v0.6 signed APK is not present in shared storage."
fi

# -------------------------------------------------
# SIGNING MATERIAL
# -------------------------------------------------

section "4. Signing and secret material"

git ls-files \
  | grep -Ei '\.(jks|keystore|p12|pfx)$' \
  > "$RAW/tracked-keystores.txt" \
  || true

if [ -s "$RAW/tracked-keystores.txt" ]; then
    fail "A keystore-like file is tracked in Git."
else
    pass "No JKS/keystore/P12/PFX signing file is tracked in Git."
fi

git grep -nE \
  'BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY' \
  > "$RAW/private-key-markers.txt" \
  2>/dev/null \
  || true

if [ -s "$RAW/private-key-markers.txt" ]; then
    fail "Private-key material marker was found in tracked source."
else
    pass "No obvious private-key PEM marker exists in tracked source."
fi

# -------------------------------------------------
# ANDROID MANIFEST
# -------------------------------------------------

section "5. Android application security"

MANIFEST="app-k9mail/src/main/AndroidManifest.xml"

grep -n \
  '<uses-permission' \
  "$MANIFEST" \
  > "$RAW/android-permissions.txt" \
  || true

grep -n \
  'android:exported="true"' \
  "$MANIFEST" \
  > "$RAW/exported-components.txt" \
  || true

if grep -q 'android:allowBackup="false"' "$MANIFEST"; then
    pass "Android application backup is explicitly disabled."
else
    fail "android:allowBackup=false is not present."
fi

if grep -q 'android:fullBackupContent="false"' "$MANIFEST"; then
    pass "Android full backup content is explicitly disabled."
else
    fail "android:fullBackupContent=false is not present."
fi

if grep -q 'android:usesCleartextTraffic="true"' "$MANIFEST"; then
    fail "Android manifest explicitly permits cleartext traffic."
elif grep -q 'android:usesCleartextTraffic="false"' "$MANIFEST"; then
    pass "Android manifest explicitly prohibits cleartext traffic."
else
    warn "usesCleartextTraffic is not explicit; verify merged-manifest/default behavior."
fi

if grep -q 'android:networkSecurityConfig=' "$MANIFEST"; then
    pass "A Network Security Config is explicitly referenced."
else
    warn "No explicit Android Network Security Config reference was found."
fi

if [ -s "$RAW/exported-components.txt" ]; then
    warn "Exported Android components exist and require explicit intent/deep-link review."
else
    pass "No explicitly exported=true component appears in this source manifest."
fi

# No new permissions introduced after production baseline

git diff \
  "$PROD_BRANCH"..HEAD \
  -- "$MANIFEST" \
  | grep '^+.*<uses-permission' \
  > "$RAW/v07-added-permissions.txt" \
  || true

if [ -s "$RAW/v07-added-permissions.txt" ]; then
    fail "v0.7 introduced an Android permission."
else
    pass "Assurance branch introduced no new Android permission."
fi

# -------------------------------------------------
# OAUTH
# -------------------------------------------------

section "6. Authentication isolation"

RELEASE_OAUTH="app-k9mail/src/release/kotlin/app/k9mail/auth/K9OAuthConfigurationFactory.kt"
DEBUG_OAUTH="app-k9mail/src/debug/kotlin/app/k9mail/auth/K9OAuthConfigurationFactory.kt"

OAUTH_OK=1

for F in "$RELEASE_OAUTH" "$DEBUG_OAUTH"; do

    if [ ! -f "$F" ]; then
        OAUTH_OK=0
        echo "Missing: $F" >> "$RAW/oauth.txt"
        continue
    fi

    grep -nE \
      'createConfigurations|emptyMap|googleusercontent|microsoftonline|yahoo|fastmail|thundermail' \
      "$F" \
      >> "$RAW/oauth.txt" \
      || true

    if ! grep -q 'emptyMap()' "$F"; then
        OAUTH_OK=0
    fi

    if grep -Eqi \
      'googleusercontent|microsoftonline|yahoo|fastmail|thundermail' \
      "$F"; then
        OAUTH_OK=0
    fi
done

if [ "$OAUTH_OK" -eq 1 ]; then
    pass "Release and debug builds do not reuse upstream OAuth registrations."
else
    fail "OAuth isolation policy is incomplete."
fi

# -------------------------------------------------
# BPM PROVISIONING
# -------------------------------------------------

section "7. BPM account provisioning"

AUTO="app-k9mail/src/main/kotlin/app/k9mail/dev/BpmAutoDiscovery.kt"

grep -nE \
  'bpm.ba|mail.bpm.ba|993|465|ConnectionSecurity' \
  "$AUTO" \
  > "$RAW/bpm-provisioning.txt" \
  || true

if grep -q '"mail.bpm.ba"' "$AUTO" \
   && grep -q '993' "$AUTO" \
   && grep -q '465' "$AUTO" \
   && grep -q 'ConnectionSecurity.TLS' "$AUTO"; then

    pass "BPM provisioning requires mail.bpm.ba with IMAP 993 and SMTP 465 over TLS."

else

    fail "BPM provisioning transport baseline is incomplete."
fi

# -------------------------------------------------
# ADDED NETWORK ENDPOINTS
# -------------------------------------------------

section "8. New network endpoint review"

git diff "$PROD_BRANCH"..HEAD -- \
    app-k9mail \
    app-common \
    core \
    feature \
  2>/dev/null \
  | grep '^+[^+]' \
  | grep -Eo \
      'https?://[^"[:space:])}]+' \
  | sort -u \
  > "$RAW/v07-added-urls.txt" \
  || true

if [ -s "$RAW/v07-added-urls.txt" ]; then
    warn "v0.7 source contains newly added URL references; manual review required."
else
    pass "No new application URL endpoint was introduced by the assurance branch."
fi

# -------------------------------------------------
# DNS
# -------------------------------------------------

section "9. BPM mail-domain security"

DOMAIN="bpm.ba"
MAILHOST="mail.bpm.ba"

dig +short A "$MAILHOST" \
  > "$RAW/mail-a.txt" \
  2>&1 || true

dig +short AAAA "$MAILHOST" \
  > "$RAW/mail-aaaa.txt" \
  2>&1 || true

dig +short MX "$DOMAIN" \
  > "$RAW/mx.txt" \
  2>&1 || true

dig +short TXT "$DOMAIN" \
  > "$RAW/domain-txt.txt" \
  2>&1 || true

dig +short TXT "_dmarc.$DOMAIN" \
  > "$RAW/dmarc.txt" \
  2>&1 || true

dig +short TXT "_mta-sts.$DOMAIN" \
  > "$RAW/mta-sts-dns.txt" \
  2>&1 || true

dig +short TXT "_smtp._tls.$DOMAIN" \
  > "$RAW/tls-rpt.txt" \
  2>&1 || true

if [ -s "$RAW/mx.txt" ]; then
    pass "MX record exists for bpm.ba."
else
    fail "No MX record was returned for bpm.ba."
fi

if tr -d '"' < "$RAW/domain-txt.txt" \
    | grep -qi 'v=spf1'; then
    pass "SPF record exists."
else
    fail "SPF record was not detected."
fi

if tr -d '"' < "$RAW/dmarc.txt" \
    | grep -qi 'v=DMARC1'; then
    pass "DMARC record exists."
else
    fail "DMARC record was not detected."
fi

if tr -d '"' < "$RAW/mta-sts-dns.txt" \
    | grep -qi 'v=STSv1'; then
    pass "MTA-STS DNS record exists."
else
    warn "MTA-STS DNS record was not detected."
fi

if tr -d '"' < "$RAW/tls-rpt.txt" \
    | grep -qi 'v=TLSRPTv1'; then
    pass "SMTP TLS Reporting record exists."
else
    warn "SMTP TLS Reporting record was not detected."
fi

# DKIM selectors cannot generally be enumerated through DNS.
# Test common cPanel/provider selectors and record evidence.

: > "$RAW/dkim-selectors.txt"

DKIM_FOUND=0

for SELECTOR in \
    default \
    mail \
    selector1 \
    selector2 \
    s1 \
    s2
do

    ANSWER="$(
        dig +short TXT \
          "${SELECTOR}._domainkey.${DOMAIN}" \
          2>/dev/null
    )"

    if [ -n "$ANSWER" ]; then
        echo "SELECTOR=$SELECTOR" >> "$RAW/dkim-selectors.txt"
        echo "$ANSWER" >> "$RAW/dkim-selectors.txt"
        echo >> "$RAW/dkim-selectors.txt"
        DKIM_FOUND=1
    fi
done

if [ "$DKIM_FOUND" -eq 1 ]; then
    pass "At least one common DKIM selector was resolved."
else
    warn "DKIM selector was not discovered automatically; obtain selector from a sent-message DKIM-Signature header."
fi

# -------------------------------------------------
# TLS
# -------------------------------------------------

section "10. Direct TLS validation"

tls_probe() {

    PORT="$1"
    LABEL="$2"

    FILE="$RAW/tls-$PORT.txt"
    CERT="$RAW/certificate-$PORT.txt"

    if timeout 20 \
        openssl s_client \
          -connect "$MAILHOST:$PORT" \
          -servername "$MAILHOST" \
          -verify_hostname "$MAILHOST" \
          -verify_return_error \
          -brief \
          </dev/null \
          > "$FILE" 2>&1
    then
        pass "$LABEL TLS certificate chain and hostname verification succeeded."
    else
        fail "$LABEL TLS validation failed or connection could not be established."
    fi

    timeout 20 \
      openssl s_client \
        -connect "$MAILHOST:$PORT" \
        -servername "$MAILHOST" \
        -showcerts \
        </dev/null \
        2>/dev/null \
      | openssl x509 \
          -noout \
          -subject \
          -issuer \
          -dates \
          -ext subjectAltName \
          > "$CERT" \
          2>&1 \
      || true
}

tls_probe 993 "IMAP"
tls_probe 465 "SMTP submission"

# -------------------------------------------------
# MTA-STS POLICY
# -------------------------------------------------

section "11. MTA-STS policy endpoint"

if curl \
    -fsS \
    --max-time 15 \
    "https://mta-sts.$DOMAIN/.well-known/mta-sts.txt" \
    > "$RAW/mta-sts-policy.txt" \
    2> "$RAW/mta-sts-curl-error.txt"
then

    if grep -qi '^version:[[:space:]]*STSv1' \
        "$RAW/mta-sts-policy.txt"; then

        pass "MTA-STS HTTPS policy is reachable and declares STSv1."

        if grep -qi '^mode:[[:space:]]*enforce' \
            "$RAW/mta-sts-policy.txt"; then
            pass "MTA-STS policy mode is enforce."
        else
            warn "MTA-STS policy is present but not confirmed in enforce mode."
        fi

    else
        fail "MTA-STS endpoint is reachable but policy format is invalid."
    fi

else
    warn "MTA-STS HTTPS policy endpoint is not currently reachable."
fi

# -------------------------------------------------
# GITHUB SBOM
# -------------------------------------------------

section "12. Software supply-chain evidence"

if [ -n "$REPO" ] && \
   gh api \
     -H "Accept: application/vnd.github+json" \
     "/repos/$REPO/dependency-graph/sbom" \
     > "$OUT/sbom-spdx.json" \
     2> "$RAW/sbom-error.txt"
then

    if jq -e '.sbom' "$OUT/sbom-spdx.json" >/dev/null 2>&1; then
        pass "GitHub dependency graph exported an SPDX SBOM."
    else
        warn "SBOM endpoint responded but no expected SBOM object was detected."
    fi

else
    warn "GitHub SPDX SBOM export is unavailable or dependency graph is disabled."
fi

# -------------------------------------------------
# DEPENDABOT
# -------------------------------------------------

if [ -n "$REPO" ] && \
   gh api \
     "/repos/$REPO/dependabot/alerts?state=open&per_page=100" \
     > "$RAW/dependabot-open.json" \
     2> "$RAW/dependabot-error.txt"
then

    ALERTS="$(
        jq 'length' \
          "$RAW/dependabot-open.json" \
          2>/dev/null \
          || echo "unknown"
    )"

    if [ "$ALERTS" = "0" ]; then
        pass "No open Dependabot alert was returned."
    else
        warn "Dependabot returned $ALERTS open alert(s); triage required."
    fi

else
    warn "Dependabot alert API is unavailable to the current GitHub token/repository."
fi

# -------------------------------------------------
# MANUAL RUNTIME VALIDATION
# -------------------------------------------------

section "13. Manual runtime validation"

cat > "$OUT/RUNTIME_CHECKLIST.md" <<'EOF'
# BPMail v0.7 Runtime Assurance Checklist

Record PASS / FAIL for each item.

## Account persistence

- [ ] governance@bpm.ba present
- [ ] vucelj_edin@bpm.ba present
- [ ] engagement@bpm.ba present
- [ ] info@bpm.ba present
- [ ] red_academy@bpm.ba present

## Core mail flow

- [ ] receive mail
- [ ] send mail
- [ ] reply
- [ ] forward
- [ ] mark read/unread
- [ ] star/unstar
- [ ] unified inbox
- [ ] per-account inbox

## Attachments

- [ ] receive attachment
- [ ] open attachment
- [ ] send attachment

## Android behavior

- [ ] notification received
- [ ] background sync
- [ ] reopen after process termination
- [ ] offline -> online recovery
- [ ] device reboot persistence

## Security behavior

- [ ] no password visible in logs/UI
- [ ] invalid password fails safely
- [ ] invalid TLS/certificate condition fails closed
- [ ] no plaintext fallback observed

## Update behavior

- [ ] v0.6 installed as update without losing accounts
- [ ] local mail/settings preserved

Do not enter real passwords into this evidence file.
EOF

warn "Runtime assurance requires completion of RUNTIME_CHECKLIST.md on the installed application."

# -------------------------------------------------
# GIT / FILE INVENTORY
# -------------------------------------------------

section "14. Evidence inventory"

git diff \
  --name-status \
  "$PROD_BRANCH"..HEAD \
  > "$RAW/v07-source-delta.txt" \
  || true

find docs/bpmail scripts \
  -maxdepth 2 \
  -type f \
  -print \
  | sort \
  > "$RAW/bpmail-governance-files.txt"

# -------------------------------------------------
# SUMMARY
# -------------------------------------------------

section "15. Assurance summary"

{
echo "PASS: $PASS_COUNT"
echo
echo "REVIEW: $WARN_COUNT"
echo
echo "FAIL: $FAIL_COUNT"
echo
} >> "$REPORT"

if [ "$FAIL_COUNT" -gt 0 ]; then

    OVERALL="REMEDIATION REQUIRED"

elif [ "$WARN_COUNT" -gt 0 ]; then

    OVERALL="PASS WITH REVIEW ITEMS"

else

    OVERALL="PASS"
fi

{
echo "**Overall status: $OVERALL**"
echo
echo "The signed BPMail v0.6 binary remains the production baseline."
echo
echo "No new APK should be created solely because this assurance report exists."
echo
echo "A new signed binary is justified only by an approved remediation or product change."
} >> "$REPORT"

# -------------------------------------------------
# EVIDENCE MANIFEST
# -------------------------------------------------

(
    cd "$OUT" || exit 1

    find . \
      -type f \
      ! -name 'SHA256SUMS.txt' \
      -print0 \
      | sort -z \
      | xargs -0 sha256sum \
      > SHA256SUMS.txt
)

PACK="$HOME/storage/shared/BPMail-v0.7-Assurance-$NOW.tar.gz"

tar \
  -czf "$PACK" \
  -C "$HOME/storage/shared" \
  "BPMail-v0.7-Assurance-$NOW"

PACK_SHA="$(sha256sum "$PACK" | awk '{print $1}')"

echo
echo "=================================================="
echo " BPMail v0.7-A ASSURANCE COMPLETE"
echo "=================================================="
echo
echo "PASS:   $PASS_COUNT"
echo "REVIEW: $WARN_COUNT"
echo "FAIL:   $FAIL_COUNT"
echo
echo "STATUS:"
echo "$OVERALL"
echo
echo "Report:"
echo "$REPORT"
echo
echo "Runtime checklist:"
echo "$OUT/RUNTIME_CHECKLIST.md"
echo
echo "Evidence directory:"
echo "$OUT"
echo
echo "Evidence pack:"
echo "$PACK"
echo
echo "Evidence pack SHA-256:"
echo "$PACK_SHA"
echo
echo "=================================================="

echo
echo "=== ASSURANCE REPORT ==="
echo

cat "$REPORT"
