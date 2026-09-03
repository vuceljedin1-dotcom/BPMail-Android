#!/data/data/com.termux/files/usr/bin/bash

set -Eeuo pipefail

ROOT="$(git rev-parse --show-toplevel)"
cd "$ROOT"

fail() {
    echo "❌ $1"
    exit 1
}

pass() {
    echo "✅ $1"
}

echo "============================================"
echo " BPMail Production Gate"
echo "============================================"

# Identity
grep -q 'applicationId = "ba.bpm.bpmail"' \
    app-k9mail/build.gradle.kts \
    || fail "Package identity nije BPMail."

grep -q 'versionCode = 6' \
    app-k9mail/build.gradle.kts \
    || fail "versionCode nije 6."

grep -q 'versionName = "0.6.0"' \
    app-k9mail/build.gradle.kts \
    || fail "versionName nije 0.6.0."

pass "BPMail package/version"

# Branding
grep -q '<string name="app_name">BPMail</string>' \
    app-k9mail/src/main/res/values/strings.xml \
    || fail "app_name nije BPMail."

pass "BPMail app identity"

# Provisioning
AUTO="app-k9mail/src/main/kotlin/app/k9mail/dev/BpmAutoDiscovery.kt"

test -f "$AUTO" \
    || fail "BpmAutoDiscovery.kt nedostaje."

grep -q '"bpm.ba"' "$AUTO" \
    || fail "BPM domain nedostaje."

grep -q '"mail.bpm.ba"' "$AUTO" \
    || fail "BPM mail host nedostaje."

grep -q '993' "$AUTO" \
    || fail "IMAP 993 nedostaje."

grep -q '465' "$AUTO" \
    || fail "SMTP 465 nedostaje."

grep -q 'ConnectionSecurity.TLS' "$AUTO" \
    || fail "TLS provisioning nije potvrđen."

pass "BPM TLS provisioning"

# OAuth isolation
for f in \
    app-k9mail/src/release/kotlin/app/k9mail/auth/K9OAuthConfigurationFactory.kt \
    app-k9mail/src/debug/kotlin/app/k9mail/auth/K9OAuthConfigurationFactory.kt
do
    if [ -f "$f" ]; then
        grep -q 'emptyMap()' "$f" \
            || fail "Upstream OAuth ostao aktivan u $f"

        if grep -Eq \
            'googleusercontent|login\.microsoftonline|login\.yahoo|thundermail|fastmail' \
            "$f"
        then
            fail "Upstream OAuth endpoint pronađen u $f"
        fi
    fi
done

pass "OAuth identity isolated"

# Android backup
MANIFEST="app-k9mail/src/main/AndroidManifest.xml"

grep -q 'android:allowBackup="false"' "$MANIFEST" \
    || fail "allowBackup nije false."

grep -q 'android:fullBackupContent="false"' "$MANIFEST" \
    || fail "fullBackupContent nije false."

pass "Sensitive backup hardening"

# No BPM-added dangerous permission
if git diff bpmail-v0.5-theme -- \
    app-k9mail/src/main/AndroidManifest.xml \
    | grep '^+' \
    | grep -q '<uses-permission'
then
    fail "v0.6 dodaje Android permission."
fi

pass "No new Android permissions"

# Licensing must be untouched
if ! git diff --quiet bpmail-v0.5-theme -- LICENSE NOTICE; then
    fail "LICENSE ili NOTICE je izmijenjen."
fi

pass "Upstream licensing preserved"

# No secrets in BPM-owned source
BPM_PATHS=(
    app-k9mail/src/main/kotlin/app/k9mail/dev
    app-k9mail/src/main/res/values/bpmail_colors.xml
    docs/bpmail
    scripts/bpmail-production-gate.sh
)

if grep -RInE \
    '(password|passwd|secret|api[_-]?key|token)[[:space:]]*=[[:space:]]*"[^"]+"' \
    "${BPM_PATHS[@]}" \
    2>/dev/null
then
    fail "Mogući hardcoded secret pronađen."
fi

pass "No obvious hardcoded BPM secrets"

# BPM code must not add telemetry/tracking
#
# Skenira se samo stvarni product/build diff.
# docs/ i scripts/ se isključuju da gate ne detektuje
# nazive analytics biblioteka iz vlastitog regexa.
TRACKING_HITS="$(
    git diff bpmail-v0.5-theme -- \
        . \
        ':(exclude)docs/**' \
        ':(exclude)scripts/**' \
    | grep '^+[^+]' \
    | grep -Ei \
      'firebase[._-]?analytics|google[._-]?analytics|mixpanel|amplitude|facebook.*sdk|advertising[_-]?id|segment\.(track|identify)|sentry\.init|datadog' \
    || true
)"

if [ -n "$TRACKING_HITS" ]; then
    echo "$TRACKING_HITS"
    fail "Analytics/tracking dependency ili kod pronađen."
fi

pass "No BPM telemetry/tracking additions"

# Contrast validation
python - <<'PY'
def srgb(v):
    v = v / 255.0
    return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4

def lum(hex_color):
    h = hex_color.lstrip("#")
    r, g, b = (
        int(h[0:2], 16),
        int(h[2:4], 16),
        int(h[4:6], 16),
    )
    return (
        0.2126 * srgb(r)
        + 0.7152 * srgb(g)
        + 0.0722 * srgb(b)
    )

def ratio(a, b):
    x, y = sorted([lum(a), lum(b)], reverse=True)
    return (x + 0.05) / (y + 0.05)

pairs = {
    "white/black": ("#FFFFFF", "#000000"),
    "neon/black": ("#8CFF00", "#000000"),
    "secondary/black": ("#B9C4B9", "#000000"),
}

for name, colors in pairs.items():
    value = ratio(*colors)
    print(f"{name}: {value:.2f}:1")
    if value < 4.5:
        raise SystemExit(
            f"Contrast gate failed: {name}"
        )

print("Accessibility contrast gate passed.")
PY

pass "WCAG-oriented contrast baseline"

# XML validity
python - <<'PY'
from pathlib import Path
import xml.etree.ElementTree as ET

targets = [
    Path("app-k9mail/src/main/AndroidManifest.xml"),
    Path("app-k9mail/src/main/res/values/themes.xml"),
    Path("app-k9mail/src/main/res/values/bpmail_colors.xml"),
]

for p in targets:
    if p.exists():
        ET.parse(p)
        print("XML OK:", p)
PY

pass "XML validation"

git diff --check \
    || fail "git diff --check nije prošao."

pass "Git whitespace validation"

echo
echo "============================================"
echo " ✅ BPMail PRODUCTION GATE PASSED"
echo "============================================"
