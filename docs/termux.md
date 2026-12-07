# Native Termux guide

## What is being built

Laravel Rust's framework is a Rust library, not a standalone executable. A Laravel Rust application depends on that library and compiles it into the application's server binary. The separate Laravel CLI provides project-management commands such as `laravel new` and `laravel dev`.

This repository is an Android/Termux adaptation of Laravel's official application skeleton. Its build compiles the framework dependency and the application into a native Android executable. It does not install or replace the separate Laravel CLI.

## Supported environment

- Native Termux on Android; no proot Linux distribution is required.
- Android ARM64 (`aarch64-linux-android`) is the currently tested target.
- Rust/Cargo, Node.js/npm, Clang, SQLite and OpenSSL are installed from Termux packages.

Android ARM64 is not interchangeable with GNU/Linux ARM64. Android uses Bionic, so do not download or execute an `aarch64-unknown-linux-gnu` release binary.

## Build and install

Clone the Termux adaptation branch and build it on the device:

    pkg update
    pkg install git
    git clone --branch feat/native-termux-app-build https://github.com/DarkLord4EverDev/laravel-rust-termux.git
    cd laravel-rust-termux
    bash scripts/termux-install.sh

The installer:

1. Installs native Termux build dependencies.
2. Builds the Laravel Rust framework dependency and application skeleton with Cargo.
3. Installs the official npm dependencies and attempts the Vite Plus production build.
4. Creates `.env`, generates the application key, and runs database migrations.

Set `SKIP_FRONTEND=1` to skip npm installation/build while testing the Rust backend. The frontend build reports a warning rather than invalidating a successful Rust build if Vite Plus is not compatible with the current Android environment.

## Run

    bash scripts/termux-start.sh

By default, the server listens on `127.0.0.1:8000`. Choose another port with:

    PORT=8001 bash scripts/termux-start.sh

The app's framework commands can be invoked through the built application binary, or through Cargo while developing:

    cargo run -- list
    cargo run -- migrate
    cargo run -- route:list

The exact command list is provided by the installed framework version. These commands are the documented fallback when the separate Laravel CLI is unavailable; this project does not create a fake `laravel` executable.

## Database

The Termux application profile uses SQLite:

    DB_CONNECTION=sqlite
    DATABASE_URL=sqlite://storage/app/database.sqlite?mode=rwc

The database is stored at `storage/app/database.sqlite`. Keep `storage/` writable and back it up if it contains important data.

## Official Laravel CLI status

As checked on 2026-12-07, Laravel CLI v0.5.2 does not publish an `aarch64-linux-android` asset. Its GNU/Linux ARM64 binary targets a different libc and must not be used on Termux.

The CLI's source repository has not been identified in Laravel's public repositories, so a native Android build of that CLI is not currently a path we can verify. The framework and application can still be built and run without it, using Cargo and the application commands above.

## Verification status

Previously verified on a physical Android ARM64 device running native Termux:

- The Laravel Rust framework library compiles natively.
- A test application compiles and runs.
- SQLite-backed migrations work.
- The application server starts on localhost.
- The homepage and `/up` return HTTP 200 after the required migrations.

The current branch's full application-skeleton installer has not yet been retested on-device. In particular, the following remain to be verified against the exact skeleton:

- Release-mode build including the skeleton's mimalloc allocator.
- `npm ci` and Vite Plus production build on Android.
- Full `npm run dev` orchestration.
- Authentication, queue, cache and other framework feature coverage.
- Long-running server reliability under Android background-process limits.

Do not treat the earlier test-app success as proof that every feature or the full frontend workflow works.

## Troubleshooting

- Missing compiler or headers: run `pkg install rust clang make pkg-config openssl libsqlite`.
- Homepage reports a missing table: run the built binary with `migrate` from the project root.
- Port already in use: choose another port with `PORT=8001`.
- Build errors: capture the complete Cargo output and include `uname -m` and `rustc -Vv`.
- Frontend errors: capture the complete `npm ci` or `npm run build` output separately from Cargo errors.

This is an experimental community adaptation, not an official Laravel project. It documents verified behavior separately from work that still needs testing.
