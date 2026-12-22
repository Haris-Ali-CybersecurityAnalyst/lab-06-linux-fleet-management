#!/bin/bash

passed=0
failed=0

check() {
    local name="$1"
    local expected="$2"
    local account="$3"
    local operation="$4"
    local file="$5"
    local rc actual

    runuser -u "$account" -- /usr/bin/python3 -c '
import os
import sys
import errno

operation, path = sys.argv[1:3]

try:
    if operation == "read":
        fd = os.open(path, os.O_RDONLY)
    else:
        fd = os.open(path, os.O_WRONLY | os.O_APPEND)

    os.close(fd)

except OSError as exc:
    if exc.errno in (errno.EACCES, errno.EPERM):
        sys.exit(13)
    print(exc, file=sys.stderr)
    sys.exit(2)
' "$operation" "$file"

    rc=$?

    case "$rc" in
        0) actual="ALLOW" ;;
        13) actual="DENY" ;;
        *) actual="ERROR" ;;
    esac

    if [[ "$actual" == "$expected" ]]; then
        echo "[PASS] $name | $actual"
        ((passed+=1))
    else
        echo "[FAIL] $name | Expected: $expected | Actual: $actual"
        ((failed+=1))
    fi
}

if [[ $EUID -ne 0 ]]; then
    echo "Run with sudo"
    exit 1
fi

ops=/srv/enterprise/operations/config.txt
app=/srv/enterprise/applications/release.txt
audit=/srv/enterprise/audit/security-report.txt

for file in "$ops" "$app" "$audit"; do
    if [[ ! -f "$file" ]]; then
        echo "Missing file: $file"
        exit 2
    fi
done

for account in ops01 dev01 auditor01 contractor01; do
    id "$account" >/dev/null || exit 2
done

echo "LAB 06 - ACCESS CONTROL VALIDATION V2"
date -Is

check "AC-001 Operations read" ALLOW ops01 read "$ops"
check "AC-002 Operations write" ALLOW ops01 write "$ops"
check "AC-003 Developer operations read" DENY dev01 read "$ops"
check "AC-004 Developer application read" ALLOW dev01 read "$app"
check "AC-005 Developer application write" ALLOW dev01 write "$app"
check "AC-006 Auditor operations read" ALLOW auditor01 read "$ops"
check "AC-007 Auditor operations write" DENY auditor01 write "$ops"
check "AC-008 Auditor report read" ALLOW auditor01 read "$audit"
check "AC-009 Auditor report write" DENY auditor01 write "$audit"
check "AC-010 Contractor operations read" DENY contractor01 read "$ops"
check "AC-011 Contractor application read" DENY contractor01 read "$app"
check "AC-012 Contractor audit read" DENY contractor01 read "$audit"
check "AC-013 Operations application read" DENY ops01 read "$app"
check "AC-014 Operations audit read" DENY ops01 read "$audit"
check "AC-015 Developer audit read" DENY dev01 read "$audit"
check "AC-016 Auditor application read" DENY auditor01 read "$app"

echo "================================"
echo "Total tests: $((passed+failed))"
echo "Passed: $passed"
echo "Failed: $failed"
echo "================================"

if [[ $failed -eq 0 ]]; then
    echo "ACCESS CONTROL VALIDATION: PASSED"
    exit 0
else
    echo "ACCESS CONTROL VALIDATION: FAILED"
    exit 1
fi
