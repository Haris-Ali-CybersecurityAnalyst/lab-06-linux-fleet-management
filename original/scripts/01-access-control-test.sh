#!/bin/bash

passed=0
failed=0

check() {
    local name="$1"
    local expected="$2"
    shift 2

    if "$@" >/dev/null 2>&1; then
        actual="ALLOW"
    else
        actual="DENY"
    fi

    if [[ "$actual" == "$expected" ]]; then
        printf "[PASS] %s | %s\n" "$name" "$actual"
        ((passed+=1))
    else
        printf "[FAIL] %s | Expected: %s | Actual: %s\n" \
            "$name" "$expected" "$actual"
        ((failed+=1))
    fi
}

if [[ $EUID -ne 0 ]]; then
    echo "Run this assessment with sudo."
    exit 1
fi

echo "LAB 06 - ENTERPRISE ACCESS CONTROL"
date -Is

ops=/srv/enterprise/operations/config.txt
app=/srv/enterprise/applications/release.txt
audit=/srv/enterprise/audit/security-report.txt

for file in "$ops" "$app" "$audit"; do
    if [[ ! -f "$file" ]]; then
        echo "Missing test fixture: $file"
        exit 2
    fi
done

for user in ops01 dev01 auditor01 contractor01; do
    if ! id "$user" >/dev/null 2>&1; then
        echo "Missing test account: $user"
        exit 2
    fi
done

check "AC-001 Operations read" ALLOW \
    runuser -u ops01 -- cat "$ops"

check "AC-002 Operations write" ALLOW \
    runuser -u ops01 -- test -w "$ops"

check "AC-003 Developer operations read" DENY \
    runuser -u dev01 -- cat "$ops"

check "AC-004 Developer application read" ALLOW \
    runuser -u dev01 -- cat "$app"

check "AC-005 Developer application write" ALLOW \
    runuser -u dev01 -- test -w "$app"

check "AC-006 Auditor operations read" ALLOW \
    runuser -u auditor01 -- cat "$ops"

check "AC-007 Auditor operations write" DENY \
    runuser -u auditor01 -- test -w "$ops"

check "AC-008 Auditor report read" ALLOW \
    runuser -u auditor01 -- cat "$audit"

check "AC-009 Auditor report write" DENY \
    runuser -u auditor01 -- test -w "$audit"

check "AC-010 Contractor operations read" DENY \
    runuser -u contractor01 -- cat "$ops"

check "AC-011 Contractor application read" DENY \
    runuser -u contractor01 -- cat "$app"

check "AC-012 Contractor audit read" DENY \
    runuser -u contractor01 -- cat "$audit"

check "AC-013 Operations application read" DENY \
    runuser -u ops01 -- cat "$app"

check "AC-014 Operations audit read" DENY \
    runuser -u ops01 -- cat "$audit"

check "AC-015 Developer audit read" DENY \
    runuser -u dev01 -- cat "$audit"

check "AC-016 Auditor application read" DENY \
    runuser -u auditor01 -- cat "$app"

echo "================================"
echo "Total tests: $((passed+failed))"
echo "Passed: $passed"
echo "Failed: $failed"
echo "================================"

if [[ $failed -eq 0 ]]; then
    echo "ACCESS CONTROL ASSESSMENT: PASSED"
    exit 0
else
    echo "ACCESS CONTROL ASSESSMENT: FAILED"
    exit 1
fi
