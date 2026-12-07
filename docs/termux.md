# Native Termux guide

## Scope

This repository targets native Termux on Android. It does not require proot, Ubuntu, or a remote Linux host. The currently tested device architecture is Android ARM64 (aarch64-linux-android).

Do not treat Android ARM64 as interchangeable with ordinary Linux ARM64. Android uses Bionic and Android-specific toolchains; a Linux aarch64-unknown-linux-gnu build is a separate target and is not covered by the current test results.

## Install

The installer is hosted on Cloudflare Pages. Run it with:

    curl -fsSL https://laravel-rust-termux.pages.dev/install | bash

To inspect the script before executing it, open https://laravel-rust-termux.pages.dev/install. The script clones or fast-forward updates this repository's termux branch in $HOME/laravel-rust-termux, then runs the local setup script. Set LARAVEL_RUST_DIR to change the checkout directory.

You can also clone and run the setup manually:

Install Termux and run:

    pkg update && pkg upgrade
    git clone --branch termux https://github.com/DarkLord4EverDev/laravel-rust-termux.git
    cd laravel-rust-termux
    bash scripts/termux-check.sh
    bash scripts/termux-install.sh

The install script installs rust, clang, make, pkg-config, openssl, and sqlite using Termux pkg. It prepares .env and storage/app, builds the app, generates an application key when absent, and runs migrations.

To install dependencies manually:

    pkg install rust clang make pkg-config openssl sqlite

## Run

    bash scripts/termux-start.sh

By default, the server listens on 127.0.0.1:8000, limiting access to the Android device itself. Change the port with PORT=8001 bash scripts/termux-start.sh.

To deliberately expose the development server to other devices on the local network, set HOST=0.0.0.0. Only do this on a trusted network.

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

Keep project files in Termux's private home directory (for example, $HOME/laravel-rust-termux) rather than shared storage for reliable Unix permissions and build behavior.

## Troubleshooting

- Port already in use: choose another port, for example PORT=8001 bash scripts/termux-start.sh.
- Missing native build tools: run pkg install rust clang make pkg-config openssl sqlite.
- Homepage reports a missing table: run cargo run -- migrate from the project root.
- Database path errors: ensure storage/app exists and is writable.
- Build errors: capture the complete Cargo error output and report Android version, uname -m, and rustc -Vv.

This guide describes a tested development setup, not a claim that every Laravel Rust feature is Android-compatible.