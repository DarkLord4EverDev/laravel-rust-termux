#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

fail() { printf '\nError: %s\n' "$*" >&2; exit 1; }
note() { printf '\n==> %s\n' "$*"; }
ok() { printf '  [ok] %s\n' "$*"; }
warn() { printf '  [!] %s\n' "$*" >&2; }

[ -n "${PREFIX:-}" ] || fail 'Run this installer inside Termux on Android.'
case "$PREFIX" in
  /data/data/com.termux/files/usr|/data/user/0/com.termux/files/usr) ;;
  *) fail "Unexpected Termux prefix: $PREFIX" ;;
esac
command -v pkg >/dev/null 2>&1 || fail 'Termux pkg is unavailable.'

ARCH="$(uname -m)"
case "$ARCH" in
  aarch64|arm64) ;;
  *) warn "Architecture $ARCH is not yet a tested target. Continuing with Termux packages." ;;
esac

printf '\nLaravel Rust · Termux toolchain setup\n'
printf '  Architecture: %s\n  Prefix:       %s\n' "$ARCH" "$PREFIX"

note 'Updating Termux package indexes'
pkg update -y

note 'Installing native development prerequisites'
pkg install -y clang curl git jq libsqlite make nodejs-lts openssl pkg-config rust sqlite

for command_name in git rustc cargo node npm; do
  command -v "$command_name" >/dev/null 2>&1 || fail "Required command is missing after installation: $command_name"
done

note 'Checking installed toolchain'
printf '  Git:    %s\n' "$(git --version)"
printf '  Rust:   %s\n' "$(rustc --version)"
printf '  Cargo:  %s\n' "$(cargo --version)"
printf '  Node:   %s\n' "$(node --version)"
printf '  npm:    %s\n' "$(npm --version)"
printf '  SQLite: %s\n' "$(sqlite3 --version | awk '{print $1}')"
ok 'Native Termux prerequisites are installed.'

note 'Checking the official Laravel CLI distribution'
if command -v laravel >/dev/null 2>&1; then
  if laravel --version 2>&1 | grep -q 'Laravel CLI'; then
    ok "Official Laravel CLI is already available: $(laravel --version 2>&1 | head -n 1)"
  else
    warn "A command named laravel exists, but it did not identify itself as the official Laravel CLI."
    warn 'It will not be replaced or overwritten.'
  fi
else
  RELEASE_JSON="$(mktemp)"
  trap 'rm -f "$RELEASE_JSON"' EXIT
  if curl -fsSL https://api.github.com/repos/laravel/cli-releases/releases/latest -o "$RELEASE_JSON"; then
    ANDROID_ASSET='laravel-cli-aarch64-linux-android.tar.xz'
    if jq -e --arg asset "$ANDROID_ASSET" '.assets[]? | select(.name == $asset)' "$RELEASE_JSON" >/dev/null; then
      note 'An official Android ARM64 CLI asset is available'
      if curl --proto '=https' --tlsv1.2 -fsSL https://laravel.com/install.sh | sh; then
        command -v laravel >/dev/null 2>&1 || fail 'The official installer finished, but laravel is not on PATH.'
        laravel --version
      else
        fail 'The official Laravel CLI installer failed on this Termux device.'
      fi
    else
      warn 'Laravel does not currently publish an Android/Termux CLI binary.'
      warn 'The Linux ARM64 GNU binary is not compatible with native Termux (Bionic).'
      warn 'No substitute laravel command will be installed.'
    fi
  else
    warn 'Could not query Laravel CLI releases. The official CLI was not installed.'
  fi
fi

cat <<'EOF'

Toolchain setup finished.

Installed prerequisites:
  - Rust and Cargo
  - Node.js LTS and npm
  - Git
  - Clang, make and pkg-config
  - OpenSSL and SQLite development libraries

Important:
  The official Laravel CLI is required for laravel new, laravel migrate
  and laravel dev. If no Android asset was available above, the machine is
  prepared but the official Laravel workflow is not yet fully available.
  Do not use a Linux GNU CLI binary on native Termux.

Vite Plus is installed as part of each Laravel Rust application's frontend
dependencies; it is not replaced with a Termux-specific implementation.

EOF
