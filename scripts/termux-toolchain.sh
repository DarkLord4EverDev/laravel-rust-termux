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
pkg install -y clang curl git libsqlite make nodejs-lts openssl pkg-config rust sqlite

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
  if laravel --version 2>&1 | grep -qi 'Laravel CLI'; then
    ok "Laravel CLI is already available: $(laravel --version 2>&1 | head -n 1)"
  else
    warn "A command named laravel already exists, but it could not be verified as Laravel's official CLI."
    warn 'It will not be replaced or overwritten.'
  fi
else
  ANDROID_ASSET='laravel-cli-aarch64-linux-android.tar.xz'
  RELEASE_PAGE="$(mktemp)"
  RELEASE_URL='https://github.com/laravel/cli-releases/releases/latest'
  HTTP_STATUS="$(curl -sSL --retry 2 -A 'Laravel-Rust-Termux-Installer' -o "$RELEASE_PAGE" -w '%{http_code}' "$RELEASE_URL" || true)"
  EFFECTIVE_URL="$(curl -sSL --retry 2 -A 'Laravel-Rust-Termux-Installer' -o /dev/null -w '%{url_effective}' "$RELEASE_URL" 2>/dev/null || true)"
  RELEASE_TAG="${EFFECTIVE_URL##*/}"

  if [ "$HTTP_STATUS" = '200' ] && grep -Fq "$ANDROID_ASSET" "$RELEASE_PAGE"; then
    case "$RELEASE_TAG" in
      v[0-9]*)
        note "Android ARM64 CLI asset found in Laravel CLI $RELEASE_TAG"
        INSTALLER="$(mktemp)"
        if curl -fL --retry 2 --progress-bar \
          "https://github.com/laravel/cli-releases/releases/download/$RELEASE_TAG/laravel-cli-installer.sh" \
          -o "$INSTALLER"; then
          sh "$INSTALLER"
          rm -f "$INSTALLER" "$RELEASE_PAGE"
          command -v laravel >/dev/null 2>&1 || fail 'Laravel CLI installer completed, but laravel is not on PATH.'
          laravel --version
        else
          rm -f "$INSTALLER" "$RELEASE_PAGE"
          fail "Could not download Laravel's official CLI installer for $RELEASE_TAG."
        fi
        ;;
      *)
        rm -f "$RELEASE_PAGE"
        warn 'An Android asset was listed, but the latest release tag could not be identified safely.'
        ;;
    esac
  elif [ "$HTTP_STATUS" = '200' ]; then
    rm -f "$RELEASE_PAGE"
    warn "Laravel's latest release page ($RELEASE_TAG) does not list an Android/Termux ARM64 CLI asset."
    warn 'The Linux ARM64 GNU binary is not compatible with native Termux (Bionic).'
    warn 'No substitute laravel command will be installed.'
  else
    rm -f "$RELEASE_PAGE"
    warn "Could not read Laravel's GitHub Releases page (HTTP ${HTTP_STATUS:-unknown})."
    warn 'This is a release-check network/access failure, not proof that an Android asset is absent.'
    warn 'The official CLI was not installed; retry the installer when GitHub is reachable.'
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
