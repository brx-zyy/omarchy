#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../../bin/omarchy-security-functions"

setup() {
  [ "$(id -u)" -eq 0 ]
  TEST_PARENT="$(mktemp -d /run/omarchy-security-test.XXXXXX)"
  chmod 0755 "$TEST_PARENT"
}

teardown() {
  rm -rf -- "$TEST_PARENT"
}

@test "accepts a root-owned directory with the expected mode" {
  run omarchy_security_assert_root_directory "$TEST_PARENT" 755
  [ "$status" -eq 0 ]
}

@test "rejects a symlink as a privileged directory" {
  ln -s "$TEST_PARENT" "$TEST_PARENT-link"
  run omarchy_security_assert_root_directory "$TEST_PARENT-link" 755
  [ "$status" -ne 0 ]
  rm -f "$TEST_PARENT-link"
}

@test "creates a private root-owned directory with mode 0700" {
  run omarchy_security_prepare_private_root_directory "$TEST_PARENT/private" "$TEST_PARENT"
  [ "$status" -eq 0 ]
  [ "$(stat -c '%u' "$TEST_PARENT/private")" = "0" ]
  [ "$(stat -c '%a' "$TEST_PARENT/private")" = "700" ]
}

@test "refuses to adopt a pre-existing directory with unsafe permissions" {
  mkdir "$TEST_PARENT/unsafe"
  chmod 0755 "$TEST_PARENT/unsafe"
  run omarchy_security_prepare_private_root_directory "$TEST_PARENT/unsafe" "$TEST_PARENT"
  [ "$status" -ne 0 ]
}
