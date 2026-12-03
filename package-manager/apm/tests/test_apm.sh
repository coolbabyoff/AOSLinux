#!/usr/bin/env bash
# AOS Package Manager (APM) — v0.1 CLI test suite
#
# Run:
#   bash package-manager/apm/tests/test_apm.sh
#
# Plain Bash test script (no external framework required).

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APM="$SCRIPT_DIR/apm"

PASS=0
FAIL=0
FAILED_NAMES=()

ok() {
  PASS=$((PASS + 1))
}

not_ok() {
  FAIL=$((FAIL + 1))
  FAILED_NAMES+=("$1")
  printf 'FAIL: %s\n' "$1"
}

# check_rc <desc> <expected_rc> <actual_rc>
check_rc() {
  if [[ "$2" == "$3" ]]; then
    ok
  else
    not_ok "$1 (expected rc=$2, got rc=$3)"
  fi
}

# check_contains <desc> <haystack> <needle>
check_contains() {
  if grep -qF -- "$3" <<< "$2"; then
    ok
  else
    not_ok "$1 (output did not contain: $3)"
  fi
}

run_apm() {
  OUT="$("$APM" "$@" 2>&1)"
  RC=$?
}

TMP_DIR=""
cleanup() {
  [[ -n "$TMP_DIR" && -d "$TMP_DIR" ]] && rm -rf "$TMP_DIR"
}
trap cleanup EXIT

create_package() {
  # $1 = package file path, $2 = control file content
  local pkgfile="$1"
  local content="$2"
  local ctrl_dir
  ctrl_dir="$(mktemp -d)"
  printf '%s\n' "$content" > "$ctrl_dir/control"
  tar -czf "$pkgfile" -C "$ctrl_dir" ./control
  rm -rf "$ctrl_dir"
}

TMP_DIR="$(mktemp -d "/tmp/opencode/apm-test.XXXXXX")"
FIXTURES="$TMP_DIR/packages"
mkdir -p "$FIXTURES"

FIREFOX_CONTROL='Package: firefox
Version: 128.0.0
Architecture: x86_64
Section: web
Priority: optional
Depends: libgtk2 (>= 3.24)
Maintainer: AOS Team <aos@aos.local>
Description: Mozilla Firefox web browser.
 The standard browser for AOS.'

CHROMIUM_CONTROL='Package: chromium
Version: 120.0.0
Architecture: x86_64
Depends: firefox
Maintainer: AOS Team <aos@aos.local>
Description: Chromium web browser.'

create_package "$FIXTURES/firefox_128.0.0_x86_64.aos" "$FIREFOX_CONTROL"
create_package "$FIXTURES/chromium_120.0.0_x86_64.aos" "$CHROMIUM_CONTROL"

STATE_FILE="$TMP_DIR/installed"
printf 'firefox 128.0.0\nchromium 120.0.0\n' > "$STATE_FILE"
EMPTY_STATE="$TMP_DIR/empty-installed"
: > "$EMPTY_STATE"

echo "== apm --help =="
run_apm --help
check_rc "apm --help returns 0" 0 "$RC"
check_contains "apm --help shows usage" "$OUT" "Usage: apm"

echo "== apm help =="
run_apm help
check_rc "apm help returns 0" 0 "$RC"
check_contains "apm help shows usage" "$OUT" "Usage: apm"

echo "== apm --version =="
run_apm --version
check_rc "apm --version returns 0" 0 "$RC"
check_contains "apm --version shows version" "$OUT" "0.1.0"

echo "== apm no command =="
run_apm
check_rc "apm without command returns non-zero" 2 "$RC"

echo "== apm unknown command =="
run_apm bogus
check_rc "apm unknown command returns 2" 2 "$RC"

echo "== apm search firefox --dir fixtures =="
APM_PACKAGES_DIR="$FIXTURES" APM_STATE_FILE="$EMPTY_STATE" run_apm search firefox --dir "$FIXTURES"
check_rc "apm search firefox returns 0" 0 "$RC"
check_contains "apm search firefox finds firefox" "$OUT" "firefox 128.0.0 x86_64"

echo "== apm search firefox (via APM_PACKAGES_DIR, no --dir) =="
APM_PACKAGES_DIR="$FIXTURES" APM_STATE_FILE="$EMPTY_STATE" run_apm search firefox
check_rc "apm search firefox (env dir) returns 0" 0 "$RC"
check_contains "apm search firefox finds firefox (env dir)" "$OUT" "firefox 128.0.0 x86_64"

echo "== apm search substring =="
APM_PACKAGES_DIR="$FIXTURES" APM_STATE_FILE="$EMPTY_STATE" run_apm search chrom
check_rc "apm search chrom returns 0" 0 "$RC"
check_contains "apm search chrom finds chromium" "$OUT" "chromium 120.0.0 x86_64"

echo "== apm search no match =="
APM_PACKAGES_DIR="$FIXTURES" APM_STATE_FILE="$EMPTY_STATE" run_apm search zzzznotfound
check_rc "apm search no match returns 0" 0 "$RC"

echo "== apm search missing pattern =="
APM_PACKAGES_DIR="$FIXTURES" APM_STATE_FILE="$EMPTY_STATE" run_apm search
check_rc "apm search without pattern returns 2" 2 "$RC"

echo "== apm search unknown option =="
APM_PACKAGES_DIR="$FIXTURES" APM_STATE_FILE="$EMPTY_STATE" run_apm search firefox --bogus
check_rc "apm search unknown option returns 2" 2 "$RC"

echo "== apm search missing directory =="
APM_PACKAGES_DIR="$TMP_DIR/does-not-exist" APM_STATE_FILE="$EMPTY_STATE" run_apm search firefox
check_rc "apm search missing dir returns 1" 1 "$RC"

echo "== apm info firefox (from package directory) =="
APM_PACKAGES_DIR="$FIXTURES" APM_STATE_FILE="$EMPTY_STATE" run_apm info firefox
check_rc "apm info firefox returns 0" 0 "$RC"
check_contains "apm info firefox shows package name" "$OUT" "Package: firefox"
check_contains "apm info firefox shows version" "$OUT" "Version: 128.0.0"

echo "== apm info unknown package =="
APM_PACKAGES_DIR="$FIXTURES" APM_STATE_FILE="$EMPTY_STATE" run_apm info notapackage
check_rc "apm info unknown package returns 1" 1 "$RC"

echo "== apm info installed firefox =="
APM_PACKAGES_DIR="$FIXTURES" APM_STATE_FILE="$STATE_FILE" run_apm info firefox
check_rc "apm info installed firefox returns 0" 0 "$RC"
check_contains "apm info installed firefox reports installed" "$OUT" "Installed: firefox 128.0.0"

echo "== apm list =="
APM_PACKAGES_DIR="$FIXTURES" APM_STATE_FILE="$STATE_FILE" run_apm list
check_rc "apm list returns 0" 0 "$RC"
check_contains "apm list shows firefox" "$OUT" "firefox 128.0.0"
check_contains "apm list shows chromium" "$OUT" "chromium 120.0.0"

echo "== apm list with empty state file =="
APM_PACKAGES_DIR="$FIXTURES" APM_STATE_FILE="$EMPTY_STATE" run_apm list
check_rc "apm list with empty state returns 0" 0 "$RC"

echo
printf 'apm v0.1 test summary: %d passed, %d failed\n' "$PASS" "$FAIL"
if [[ "$FAIL" -ne 0 ]]; then
  printf 'Failed tests:\n'
  printf '  - %s\n' "${FAILED_NAMES[@]}"
  exit 1
fi
exit 0
