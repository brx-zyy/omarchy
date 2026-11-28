#!/usr/bin/env bats

CHECKER="$BATS_TEST_DIRNAME/../../bin/omarchy-git-url-check"

@test "requires a non-empty URL" {
  run "$CHECKER"
  [ "$status" -ne 0 ]
}

@test "rejects the ext transport helper command form" {
  run "$CHECKER" 'ext::sh -c id'
  [ "$status" -ne 0 ]
}

@test "rejects arbitrary double-colon remote helpers" {
  run "$CHECKER" 'git-remote-evil::payload'
  [ "$status" -ne 0 ]
}

@test "rejects unknown URL schemes" {
  run "$CHECKER" 'eviltransport://example.invalid/repo'
  [ "$status" -ne 0 ]
}

@test "rejects option-shaped input" {
  run "$CHECKER" '--upload-pack=sh'
  [ "$status" -ne 0 ]
}

@test "accepts explicitly supported URL transports" {
  for url in \
    'https://github.com/omacom/omarchy.git' \
    'http://example.invalid/repo.git' \
    'ssh://git@example.invalid/repo.git' \
    'git+ssh://git@example.invalid/repo.git' \
    'ssh+git://git@example.invalid/repo.git' \
    'git@example.invalid:owner/repo.git' \
    '/srv/git/repo.git' \
    './repo.git'
  do
    run "$CHECKER" "$url"
    [ "$status" -eq 0 ]
  done
}
