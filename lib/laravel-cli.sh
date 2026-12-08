tmo_fail() { printf '\nError: %s\n' "$*" >&2; return 1; }
tmo_note() { printf '\n==> %s\n' "$*"; }
tmo_ok() { printf '  [ok] %s\n' "$*"; }

tmo_require_termux() {
    [ -n "${PREFIX:-}" ] || { tmo_fail "Run this script inside Termux."; return 1; }
    case "$PREFIX" in
        /data/data/com.termux/files/usr|/data/user/0/com.termux/files/usr) ;;
        *) tmo_fail "Unexpected Termux prefix: $PREFIX"; return 1 ;;
    esac
    case "$(uname -m)" in aarch64|arm64) ;; *) tmo_fail "Only Android ARM64 is supported."; return 1 ;; esac
    command -v pkg >/dev/null 2>&1 || { tmo_fail "Termux pkg is unavailable."; return 1; }
}

tmo_backup_path() {
    local path="$1" backup
    [ -e "$path" ] || [ -L "$path" ] || return 0
    backup="$path.bak"
    if [ -e "$backup" ] || [ -L "$backup" ]; then
        local stamp suffix
        stamp="$(date +%Y%m%d%H%M%S)"
        suffix=0
        backup="$path.bak.$stamp"
        while [ -e "$backup" ] || [ -L "$backup" ]; do
            suffix=$((suffix + 1))
            backup="$path.bak.$stamp.$suffix"
        done
    fi
    cp -a "$path" "$backup"
}

tmo_install_packages() {
    tmo_note "Updating Termux package indexes"
    pkg update -y
    tmo_note "Installing Termux build and compatibility packages"
    pkg install -y glibc-repo
    pkg update -y
    pkg install -y clang coreutils curl file git glibc jq make nodejs-lts openssl patchelf pkg-config rust sqlite termux-tools xz-utils
    for tool in curl jq patchelf sha256sum tar rustc cargo node npm readlink termux-fix-shebang; do
        command -v "$tool" >/dev/null 2>&1 || { tmo_fail "Missing required command: $tool"; return 1; }
    done
    [ -x "$PREFIX/glibc/lib/ld-linux-aarch64.so.1" ] || { tmo_fail "glibc loader not found; no system library files were changed."; return 1; }
    tmo_ok "Termux toolchain and glibc runtime are available."
}

tmo_install_cli() {
    local api tag asset checksum_url archive_url stage binary expected actual cli_dir cli_bin wrapper tmp_link metadata
    api="https://api.github.com/repos/laravel/cli-releases/releases/latest"
    asset="laravel-cli-aarch64-unknown-linux-gnu.tar.xz"
    cli_dir="$HOME/.laravel/bin"
    cli_bin="$cli_dir/laravel.bin"
    wrapper="$cli_dir/laravel"
    tmo_note "Checking the official Laravel CLI release"
    metadata="$(mktemp)"
    if ! curl -fsSL --retry 2 -H 'Accept: application/vnd.github+json' "$api" -o "$metadata"; then
        rm -f "$metadata"; tmo_fail "Could not retrieve Laravel CLI release metadata."; return 1
    fi
    tag="$(jq -r '.tag_name // empty' "$metadata")"
    archive_url="$(jq -r --arg name "$asset" '.assets[]? | select(.name == $name) | .browser_download_url' "$metadata" | head -n 1)"
    checksum_url="$(jq -r --arg name "$asset.sha256" '.assets[]? | select(.name == $name) | .browser_download_url' "$metadata" | head -n 1)"
    rm -f "$metadata"
    [ -n "$tag" ] && [ -n "$archive_url" ] && [ -n "$checksum_url" ] || { tmo_fail "The official release has no expected Linux ARM64 archive/checksum."; return 1; }

    if [ -x "$cli_bin" ] &&
       [ -x "$wrapper" ] &&
       [ -L "$PREFIX/bin/laravel" ] &&
       [ "$(readlink "$PREFIX/bin/laravel")" = "$wrapper" ] &&
       grep -Fq '# TMO_WRAPPER_REVISION=2' "$wrapper"; then
        local installed_version
        installed_version="$( ( unset LD_PRELOAD; LARAVEL_CLI_DISABLE_UPDATE=1 "$cli_bin" --version ) 2>&1 || true )"
        if printf '%s\n' "$installed_version" | grep -Fq "$tag"; then
            tmo_ok "Laravel CLI $tag and its Termux wrapper are already current; skipping replacement."
            return 0
        fi
    fi

    stage="$(mktemp -d "$HOME/.laravel-stage.XXXXXX")"
    mkdir -p "$cli_dir"
    if ! curl -fL --retry 2 --progress-bar "$archive_url" -o "$stage/cli.tar.xz" ||
       ! curl -fsSL --retry 2 "$checksum_url" -o "$stage/cli.sha256"; then
        rm -rf "$stage"; tmo_fail "Could not download the CLI archive and checksum."; return 1
    fi
    expected="$(awk 'NR == 1 {print $1}' "$stage/cli.sha256")"
    actual="$(sha256sum "$stage/cli.tar.xz" | awk '{print $1}')"
    [ -n "$expected" ] && [ "$expected" = "$actual" ] || { rm -rf "$stage"; tmo_fail "CLI checksum verification failed."; return 1; }

    mkdir "$stage/unpacked"
    tar -xJf "$stage/cli.tar.xz" -C "$stage/unpacked" || { rm -rf "$stage"; tmo_fail "Could not extract CLI archive."; return 1; }
    binary="$(find "$stage/unpacked" -type f -perm /111 -print -quit)"
    [ -n "$binary" ] || { rm -rf "$stage"; tmo_fail "No executable found in release archive."; return 1; }
    cp "$binary" "$stage/laravel.bin"
    patchelf --set-interpreter "$PREFIX/glibc/lib/ld-linux-aarch64.so.1" --set-rpath "$PREFIX/glibc/lib" "$stage/laravel.bin" || {
        rm -rf "$stage"; tmo_fail "Could not patch the staged CLI."; return 1;
    }

    tmo_note "Testing the staged CLI before replacing the current installation"
    if ! ( unset LD_PRELOAD; LARAVEL_CLI_DISABLE_UPDATE=1 "$stage/laravel.bin" --version ) >"$stage/version.txt" 2>&1; then
        cat "$stage/version.txt" >&2
        rm -rf "$stage"
        tmo_fail "Patched CLI failed to start. Existing installation was left untouched."
        return 1
    fi
    cat "$stage/version.txt"

    cat > "$stage/wrapper" <<WRAPPER
#!${PREFIX}/bin/sh
# TMO_WRAPPER_REVISION=2
CLI_BIN="\$HOME/.laravel/bin/laravel.bin"

run_cli() (
    unset LD_PRELOAD
    export LARAVEL_CLI_DISABLE_UPDATE=1
    exec "\$CLI_BIN" "\$@"
)

run_cli "\$@"
status=\$?
[ "\$status" -eq 0 ] || exit "\$status"

if [ "\${1:-}" = "new" ]; then
    shift
    rust_app=0
    app_name=
    skip_value=0
    for arg in "\$@"; do
        if [ "\$skip_value" -eq 1 ]; then
            skip_value=0
            continue
        fi
        case "\$arg" in
            --rust) rust_app=1 ;;
            --branch|--database|--database-url|--github|--organization|--name|--path|--preset|--starter-kit|--stack|--template|--version)
                skip_value=1
                ;;
            --*=*|--*) ;;
            *)
                [ -n "\$app_name" ] || app_name="\$arg"
                ;;
        esac
    done

    if [ "\$rust_app" -eq 1 ] && [ -n "\$app_name" ]; then
        case "\$app_name" in
            .|..) app_path= ;;
            /*) app_path="\$app_name" ;;
            *) app_path="\$PWD/\$app_name" ;;
        esac
        if [ -n "\$app_path" ] && [ -d "\$app_path" ]; then
            app_path=\$(CDPATH= cd -- "\$app_path" && pwd -P) || app_path=
        fi

        if [ -n "\$app_path" ] && [ -d "\$app_path" ] &&
           [ -f "\$app_path/Cargo.toml" ] &&
           [ -f "\$app_path/.env" ] &&
           { grep -q 'database-postgres' "\$app_path/Cargo.toml" ||
             grep -q 'database-sqlite' "\$app_path/Cargo.toml"; }; then
            printf '\\nLaravel Rust · Termux configuration\\n'

            if grep -q 'database-postgres' "\$app_path/Cargo.toml"; then
                sed -i 's/"database-postgres"/"database-sqlite"/g' "\$app_path/Cargo.toml"
            fi

            mkdir -p "\$app_path/storage/app"
            for setting in 'DB_CONNECTION=sqlite' 'DATABASE_URL=sqlite://storage/app/database.sqlite?mode=rwc'; do
                key="\${setting%%=*}"
                if grep -q "^\$key=" "\$app_path/.env"; then
                    sed -i "s|^\$key=.*|\$setting|" "\$app_path/.env"
                else
                    printf '%s\\n' "\$setting" >> "\$app_path/.env"
                fi
            done

            if command -v termux-fix-shebang >/dev/null 2>&1 &&
               [ -d "\$app_path/node_modules/.bin" ]; then
                for entry in "\$app_path/node_modules/.bin/"*; do
                    [ -e "\$entry" ] || [ -L "\$entry" ] || continue
                    resolved=\$(readlink -f -- "\$entry" 2>/dev/null) || continue
                    case "\$resolved" in
                        "\$app_path"/node_modules/*) ;;
                        *) continue ;;
                    esac
                    [ -f "\$resolved" ] || continue
                    IFS= read -r first_line < "\$resolved" || :
                    case "\$first_line" in
                        '#!'*) termux-fix-shebang "\$resolved" ;;
                    esac
                done
            fi

            printf 'SQLite defaults configured. Run laravel migrate from the project directory.\\n'
            printf 'Vite Plus has no published Android binding yet; frontend commands remain unverified.\\n'
        fi
    fi
fi
exit 0
WRAPPER
    chmod 755 "$stage/wrapper"
    if ! sh -n "$stage/wrapper"; then
        rm -rf "$stage"
        tmo_fail "Generated Laravel wrapper failed shell syntax validation; existing installation was left untouched."
        return 1
    fi

    [ ! -e "$cli_bin" ] || tmo_backup_path "$cli_bin"
    mv "$stage/laravel.bin" "$cli_bin"
    [ ! -e "$wrapper" ] || tmo_backup_path "$wrapper"
    mv "$stage/wrapper" "$wrapper"

    tmp_link="$PREFIX/bin/.laravel-link.$$"
    rm -f "$tmp_link"
    ln -s "$wrapper" "$tmp_link"
    if [ -e "$PREFIX/bin/laravel" ] || [ -L "$PREFIX/bin/laravel" ]; then tmo_backup_path "$PREFIX/bin/laravel"; fi
    mv -f "$tmp_link" "$PREFIX/bin/laravel"
    rm -rf "$stage"
    tmo_ok "Laravel CLI $tag installed."
}

tmo_install() {
    set -Eeuo pipefail
    tmo_require_termux
    tmo_install_packages
    tmo_install_cli
    printf '\nNext: laravel --version\n'
}

tmo_upgrade() {
    set -Eeuo pipefail
    tmo_require_termux
    tmo_note "Updating Termux packages"
    pkg update -y
    pkg upgrade -y
    tmo_install_packages
    tmo_install_cli
    printf '\nUpgrade complete. Existing backups were preserved.\n'
}
