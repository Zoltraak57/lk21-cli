# lk21-cli tests: version comparison and self-update.

assert_eq "0" "$(version_gt 0.2.0 0.1.9; echo $?)" \
    "version_gt accepts a newer patch version"
assert_eq "0" "$(version_gt 1.0 0.9.9; echo $?)" \
    "version_gt compares numeric parts, not strings"
assert_eq "0" "$(version_gt 0.2.0 0.1.9; echo $?)" \
    "version_gt accepts a newer minor version"
assert_eq "1" "$(version_gt 0.2.0 0.2.0; echo $?)" \
    "version_gt rejects an equal version"
assert_eq "1" "$(version_gt 0.1.9 0.2.0; echo $?)" \
    "version_gt rejects an older version"
assert_eq "1" "$(version_gt 1.0.0 1.0; echo $?)" \
    "version_gt treats missing parts as zero"

_tmp_update="$(mktemp -d 2>/dev/null || mktemp -d -t lk21-update)"
_copy="$_tmp_update/lk21-cli"
_remote="$_tmp_update/remote.sh"

# Fake a newer release published upstream.
cp ../lk21-cli "$_copy"
chmod 755 "$_copy"
printf '#!/bin/sh\n# lk21-cli - test release\nversion_number="9.9.9"\n:\n' >"$_remote"

update_url="file://$_remote"
_out="$(self_update "$_copy" 2>&1)"
assert_contains "Updated lk21-cli: $version_number -> 9.9.9" "$_out" \
    "self_update reports the version it installed"
assert_eq "9.9.9" "$(sed -n 's/^version_number="\([^"]*\)".*/\1/p' "$_copy")" \
    "self_update replaces the script with the newer release"
assert_eq "0" "$( [ -x "$_copy" ]; echo $?)" \
    "self_update keeps the script executable"

# The same version is a no-op.
cp ../lk21-cli "$_copy"
printf '#!/bin/sh\n# lk21-cli - test release\nversion_number="%s"\n:\n' \
    "$version_number" >"$_remote"
_out="$(self_update "$_copy" 2>&1)"
assert_contains "Already up to date ($version_number)" "$_out" \
    "self_update skips an identical version"
assert_eq "$version_number" \
    "$(sed -n 's/^version_number="\([^"]*\)".*/\1/p' "$_copy")" \
    "self_update leaves an up-to-date script alone"

# A downloaded file that is not the CLI must never be installed.
printf 'not a shell script\n' >"$_remote"
_out="$( (self_update "$_copy") 2>&1)"
assert_eq "1" "$( (self_update "$_copy") >/dev/null 2>&1; echo $?)" \
    "self_update rejects a file that is not lk21-cli"
assert_eq "$version_number" \
    "$(sed -n 's/^version_number="\([^"]*\)".*/\1/p' "$_copy")" \
    "self_update does not touch the script after a bad download"

# Updating through a symlink must replace the target and keep the link.
cp ../lk21-cli "$_copy"
printf '#!/bin/sh\n# lk21-cli - test release\nversion_number="9.9.9"\n:\n' >"$_remote"
ln -s "$_copy" "$_tmp_update/link"
self_update "$_tmp_update/link" >/dev/null 2>&1
assert_eq "9.9.9" \
    "$(sed -n 's/^version_number="\([^"]*\)".*/\1/p' "$_copy")" \
    "self_update follows a symlink and replaces the target"
assert_eq "0" "$( [ -L "$_tmp_update/link" ]; echo $?)" \
    "self_update keeps the symlink in place"

rm -rf "$_tmp_update"
