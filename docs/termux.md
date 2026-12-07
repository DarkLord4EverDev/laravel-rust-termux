# Native Termux guide

## Scope

This repository targets native Termux on Android. It does not require proot, Ubuntu, or a remote Linux host. The currently tested device architecture is Android ARM64 (aarch64-linux-android).

Do not treat Android ARM64 as interchangeable with ordinary Linux ARM64. Android uses Bionic and Android-specific toolchains; a Linux aarch64-unknown-linux-gnu build is a separate target and is not covered by the current test results.

## Install

Run the Cloudflare Pages installer:

    curl -fsSL https://laravel-rust-termux.pages.dev/install | bash

It clones or updates the termux branch in $HOME/laravel-rust-termux. Set LARAVEL_RUST_DIR to use another checkout directory.

The setup offers two installation paths:

1. **Prebuilt binary:** downloads the latest Android ARM64 release asset when one has been published.
2. **Compile on device:** uses Termux Rust and Cargo to build the application locally.

If the prebuilt asset is missing or unavailable, the installer automatically falls back to on-device compilation. Choose the source option directly with LARAVEL_RUST_BUILD_MODE=source, or request the prebuilt option with LARAVEL_RUST_BUILD_MODE=binary. For non-interactive installs, source compilation is the default.

The expected release asset name for Android ARM64 is `laravel-rust-skeleton-aarch64-linux-android`. Until a release publishes that asset, use the source build option.

To install manually:

    pkg update && pkg upgrade
    pkg install git curl openssl sqlite
    git clone --branch termux https://github.com/DarkLord4EverDev/laravel-rust-termux.git
    cd laravel-rust-termux
    bash scripts/termux-check.sh
    bash scripts/termux-install.sh

## Run

    bash scripts/termux-start.sh

By default, the server listens on 127.0.0.1:8000. Change the port with PORT=8001 bash scripts/termux-start.sh.

To expose the development server to other devices on a trusted local network, set HOST=0.0.0.0.

## Database

The Termux profile defaults to SQLite:

    DB_CONNECTION=sqlite
    DATABASE_URL=sqlite://storage/app/database.sqlite?mode=rwc

The database is stored at storage/app/database.sqlite. Keep this directory writable and back it up if it contains important data.

## Compatibility status

Verified on a physical Android ARM64 device using native Termux:

- Rust and Cargo compilation of the Laravel Rust framework library.
- Application skeleton compilation with the SQLite feature.
- SQLite database initialization and migrations.
- Server startup on localhost.
- Health endpoint and homepage returning HTTP 200 after migrations.

The new prebuilt-binary download path has not yet been exercised because no Android ARM64 release asset has been published. The installer expects the asset name documented above.

Not yet verified:

- Authentication and registration flows.
- Cache and queue behavior under load.
- Redis and SQS services on Android.
- File uploads, mail, broadcasting, and Inertia/Vite frontend workflows.
- Long-running server reliability under Android background-process limits.
- Production deployment, performance benchmarks, and non-ARM64 devices.
- Ordinary Linux ARM64 builds.

## Android lifecycle notes

Android may stop background processes to conserve resources. A development server is not guaranteed to remain alive after Termux is backgrounded for a long time or Android applies battery restrictions. Use a foreground Termux session while developing; do not assume systemd or conventional Linux service management is available.

Keep project files in Termux's private home directory rather than shared storage for reliable Unix permissions and build behavior.

## Troubleshooting

- Port already in use: choose another port, for example PORT=8001 bash scripts/termux-start.sh.
- Missing compiler: run pkg install rust clang make pkg-config.
- Homepage reports a missing table: run the installed binary with migrate from the project root, or rerun bash scripts/termux-install.sh.
- Database path errors: ensure storage/app exists and is writable.
- Build errors: capture the complete Cargo error output and report Android version, uname -m, and rustc -Vv.

This guide describes a tested development setup, not a claim that every Laravel Rust feature is Android-compatible.