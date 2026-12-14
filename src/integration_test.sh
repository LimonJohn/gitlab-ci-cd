#!/usr/bin/env bash
set -u

APP="code-samples/DO"
FAILED=0

check_output() {
    local desc="$1" expected="$2" got="$3"
    if [ "$got" = "$expected" ]; then
        echo "PASS: $desc"
    else
        echo "FAIL: $desc"
        echo "  expected: [$expected]"
        echo "  got:      [$got]"
        FAILED=1
    fi
}

check_output "argument 1"    "Learning to Linux"              "$($APP 1)"
check_output "argument 2"    "Learning to work with Network"  "$($APP 2)"
check_output "argument 3"    "Learning to Monitoring"         "$($APP 3)"
check_output "argument 4"    "Learning to extra Monitoring"   "$($APP 4)"
check_output "argument 5"    "Learning to Docker"             "$($APP 5)"
check_output "argument 6"    "Learning to CI/CD"              "$($APP 6)"

out=$($APP 10 2>&1)
rc=$?
if [ "$out" = "Bad number!" ] && [ "$rc" -eq 254 ]; then
    echo "PASS: out-of-range argument"
else
    echo "FAIL: out-of-range argument (rc=$rc, out=[$out])"
    FAILED=1
fi

out=$($APP 2>&1)
rc=$?
if [ "$out" = "Bad number of arguments!" ] && [ "$rc" -eq 255 ]; then
    echo "PASS: missing argument"
else
    echo "FAIL: missing argument (rc=$rc, out=[$out])"
    FAILED=1
fi

if [ "$FAILED" -eq 0 ]; then
    echo "Integration tests: all passed"
    exit 0
else
    echo "Integration tests: failed"
    exit 1
fi