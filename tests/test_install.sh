# Installer end-to-end tests. No network: local checkout or file:// URLs.

_install_version() {
    sed -n 's/^version_number="\([^"]*\)".*/\1/p' "../$1" | head -n 1
}

_install_new() {
    _install_tmp="$(mktemp -d 2>/dev/null || mktemp -d -t lk21-install)"
    mkdir -p "$_install_tmp/home" "$_install_tmp/state" "$_install_tmp/bin"
    _install_out=""
    _install_status=0
}

_install_run() {
    _install_status=0
    _install_out="$(HOME="$_install_tmp/home" \
        XDG_STATE_HOME="$_install_tmp/state" \
        PATH="/usr/bin:/bin" \
        sh ../install.sh --prefix "$_install_tmp/bin" --no-deps "$@" </dev/null 2>&1)" ||
        _install_status=$?
}

_install_clean() {
    rm -rf "$_install_tmp"
}

# Default install: one command, executable, correct version.
_install_new
_install_run --yes --lang en
assert_eq "0" "$_install_status" "installer succeeds non-interactively"
assert_eq "yes" "$([ -x "$_install_tmp/bin/lk21-cli" ] && echo yes)" \
    "installer installs lk21-cli"
assert_eq "$(_install_version lk21-cli)" \
    "$(LK21_CLI_LIB=0 "$_install_tmp/bin/lk21-cli" --version)" \
    "the installed script reports its version"
assert_contains "export PATH" "$_install_out" \
    "installer warns when the prefix is not in PATH"
mkdir -p "$_install_tmp/state/lk21-cli"
printf 'keep-me\n' >"$_install_tmp/state/lk21-cli/history"
_install_run --yes --lang en
assert_eq "0" "$_install_status" "re-running the installer succeeds"
assert_eq "keep-me" "$(cat "$_install_tmp/state/lk21-cli/history")" \
    "re-running the installer does not touch history"
_install_clean

# Prefix with a space.
_install_new
_install_out="$(HOME="$_install_tmp/home" XDG_STATE_HOME="$_install_tmp/state" \
    PATH="/usr/bin:/bin" sh ../install.sh --prefix "$_install_tmp/my bin" \
    --yes --no-deps --lang en </dev/null 2>&1)"
assert_eq "yes" "$([ -x "$_install_tmp/my bin/lk21-cli" ] && echo yes)" \
    "installer handles a prefix containing a space"
_install_clean

# Help in both languages, plus locale detection.
_install_new
_help_en="$(PATH="/usr/bin:/bin" sh ../install.sh --help --lang en 2>&1)"
assert_contains "Usage: sh install.sh" "$_help_en" "--help is English by default"
_help_id="$(PATH="/usr/bin:/bin" sh ../install.sh --help --lang id 2>&1)"
assert_contains "Pemakaian" "$_help_id" "--help is translated to Indonesian"
_help_auto="$(LC_ALL= LC_MESSAGES= LANG=id_ID.UTF-8 PATH="/usr/bin:/bin" \
    sh ../install.sh --help 2>&1)"
assert_contains "Pemakaian" "$_help_auto" \
    "an Indonesian locale selects Indonesian automatically"
_install_clean

# Interactive confirmation: yes installs.
_install_new
_install_out="$(printf 'y\n' | HOME="$_install_tmp/home" \
    XDG_STATE_HOME="$_install_tmp/state" PATH="/usr/bin:/bin" \
    sh ../install.sh --prefix "$_install_tmp/bin" --no-deps --interactive --lang en 2>&1)"
assert_eq "0" "$?" "interactive installer succeeds"
assert_contains "Install lk21-cli" "$_install_out" \
    "interactive installer asks before installing"
assert_eq "yes" "$([ -x "$_install_tmp/bin/lk21-cli" ] && echo yes)" \
    "confirming the prompt installs lk21-cli"
_install_clean

# Declining the confirmation installs nothing.
_install_new
_install_out="$(printf 'n\n' | HOME="$_install_tmp/home" \
    XDG_STATE_HOME="$_install_tmp/state" PATH="/usr/bin:/bin" \
    sh ../install.sh --prefix "$_install_tmp/bin" --no-deps --interactive --lang en 2>&1)"
assert_eq "no" "$([ -e "$_install_tmp/bin/lk21-cli" ] && echo yes || echo no)" \
    "declining the confirmation installs nothing"
assert_contains "Cancelled" "$_install_out" "declining reports cancellation"
_install_clean

# Indonesian wrapper.
_install_new
_install_out="$(HOME="$_install_tmp/home" XDG_STATE_HOME="$_install_tmp/state" \
    PATH="/usr/bin:/bin" sh ../install.id.sh --prefix "$_install_tmp/bin" \
    --yes --no-deps 2>&1)"
assert_contains "Terpasang" "$_install_out" "install.id.sh forces Indonesian"
assert_eq "yes" "$([ -x "$_install_tmp/bin/lk21-cli" ] && echo yes)" \
    "install.id.sh installs lk21-cli"
_install_clean

# Download mode: run install.sh alone against a file:// base.
_install_new
mkdir -p "$_install_tmp/alone"
cp ../install.sh "$_install_tmp/alone/install.sh"
_install_out="$(HOME="$_install_tmp/home" XDG_STATE_HOME="$_install_tmp/state" \
    PATH="/usr/bin:/bin" LK21_INSTALL_URL="file://$(cd .. && pwd)" \
    sh "$_install_tmp/alone/install.sh" --prefix "$_install_tmp/bin" \
    --yes --no-deps --lang en </dev/null 2>&1)"
assert_eq "yes" "$([ -x "$_install_tmp/bin/lk21-cli" ] && echo yes)" \
    "download mode installs lk21-cli from LK21_INSTALL_URL"
_install_clean

# Failed download leaves no partial install.
_install_new
mkdir -p "$_install_tmp/alone" "$_install_tmp/empty"
cp ../install.sh "$_install_tmp/alone/install.sh"
_install_out="$(HOME="$_install_tmp/home" XDG_STATE_HOME="$_install_tmp/state" \
    PATH="/usr/bin:/bin" LK21_INSTALL_URL="file://$_install_tmp/empty" \
    sh "$_install_tmp/alone/install.sh" --prefix "$_install_tmp/bin" \
    --yes --no-deps --lang en </dev/null 2>&1)"
assert_eq "1" "$?" "a failed download exits non-zero"
assert_eq "no" "$([ -e "$_install_tmp/bin/lk21-cli" ] && echo yes || echo no)" \
    "a failed download leaves no partial install"
_install_clean

# Missing fzf warns but installs; --no-deps silences the warning.
_install_new
mkdir -p "$_install_tmp/tools"
for _c in sh install mkdir dirname mktemp sed grep head cat rm chmod cp env; do
    _p="$(command -v "$_c" 2>/dev/null)" && ln -s "$_p" "$_install_tmp/tools/$_c"
done
_install_out="$(HOME="$_install_tmp/home" XDG_STATE_HOME="$_install_tmp/state" \
    PATH="$_install_tmp/tools" sh ../install.sh --prefix "$_install_tmp/bin" \
    --yes --lang en </dev/null 2>&1)"
assert_eq "yes" "$([ -x "$_install_tmp/bin/lk21-cli" ] && echo yes)" \
    "missing dependencies do not block installation"
assert_contains "fzf" "$_install_out" "missing fzf produces a hint"
_install_clean

# --no-deps silences the dependency warnings.
_install_new
mkdir -p "$_install_tmp/tools"
for _c in sh install mkdir dirname mktemp sed grep head cat rm chmod cp env; do
    _p="$(command -v "$_c" 2>/dev/null)" && ln -s "$_p" "$_install_tmp/tools/$_c"
done
_install_out="$(HOME="$_install_tmp/home" XDG_STATE_HOME="$_install_tmp/state" \
    PATH="$_install_tmp/tools" sh ../install.sh --prefix "$_install_tmp/bin" \
    --yes --no-deps --lang en </dev/null 2>&1)"
case "$_install_out" in
    *fzf*) _no_deps_hint="yes" ;;
    *) _no_deps_hint="no" ;;
esac
assert_eq "no" "$_no_deps_hint" "--no-deps skips dependency hints"
_install_clean

# Indonesian wrapper downloads install.sh when run alone.
_install_new
mkdir -p "$_install_tmp/alone"
cp ../install.id.sh "$_install_tmp/alone/install.id.sh"
_install_out="$(HOME="$_install_tmp/home" XDG_STATE_HOME="$_install_tmp/state" \
    PATH="/usr/bin:/bin" LK21_INSTALL_URL="file://$(cd .. && pwd)" \
    sh "$_install_tmp/alone/install.id.sh" --prefix "$_install_tmp/bin" \
    --yes --no-deps </dev/null 2>&1)"
assert_contains "Terpasang" "$_install_out" \
    "install.id.sh keeps Indonesian when downloaded"
_install_clean
