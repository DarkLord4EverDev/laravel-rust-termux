# Native Termux guide

## Build and installation model

GitHub Actions builds the application for Android ARM64 using the Android NDK and Rust's `aarch64-linux-android` target. The workflow also builds the official frontend dependencies and packages the executable together with the compiled frontend assets.

The Termux installer only downloads and installs that release bundle. It does not install Rust, Clang, Node.js, npm, the Android SDK, or the NDK on your phone, and it does not compile anything locally.

Laravel Rust's framework is a library compiled into the application server binary. The separate Laravel CLI is a different tool. This project does not invent a replacement `laravel` command.

## Supported environment

- Native Termux on Android; no proot Linux distribution is required.
- Android ARM64 (`aarch64-linux-android`) is the initial release target.
- The CI build uses an Android NDK toolchain and Bionic-compatible Rust target.
- Do not use an `aarch64-unknown-linux-gnu` executable on Termux.

## Install

After a GitHub Actions build has published an Android release:

    curl -fsSL https://laravel-rust-termux.pages.dev/install | bash

The installer obtains the release bundle from GitHub Releases, installs the application binary and prebuilt frontend assets, creates `.env`, generates the application key, and runs migrations.

To install from a source checkout:

    git clone --branch feat/native-termux-app-build https://github.com/DarkLord4EverDev/laravel-rust-termux.git
    cd laravel-rust-termux
    bash scripts/termux-install.sh

The source checkout is used for configuration, migrations and runtime files; it is not compiled on the phone.

## GitHub Actions build

The workflow `.github/workflows/android.yml`:

1. Runs on GitHub-hosted Ubuntu.
2. Installs the Android SDK and NDK.
3. Adds Rust target `aarch64-linux-android`.
4. Builds the official npm dependency tree and Vite Plus frontend.
5. Cross-compiles the Laravel Rust application with Cargo for Android ARM64.
6. Uploads a CI artifact for pull requests and branch builds.
7. On a version tag (`v*`), packages the executable and `public/build` assets and attaches the archive to the GitHub Release.

The release asset name is `laravel-rust-termux-aarch64-linux-android.tar.gz`.

## Run

    bash scripts/termux-start.sh

By default, the server listens on `127.0.0.1:8000`. Choose another port with:

    PORT=8001 bash scripts/termux-start.sh

## Database

The Termux application profile uses SQLite:

    DB_CONNECTION=sqlite
    DATABASE_URL=sqlite://storage/app/database.sqlite?mode=rwc

The framework's SQLite dependency uses its bundled SQLite build, so the runtime package is not a host GNU/Linux library dependency. The installer installs Termux's SQLite package for local database tooling.

## Laravel CLI status

The separate official Laravel CLI release v0.5.2 did not publish an `aarch64-linux-android` asset when checked on 2026-12-07. Its GNU/Linux ARM64 executable targets a different libc and must not be used on Termux.

The framework's application commands can be invoked through the built application binary or with Cargo in a development environment, for example `cargo run -- migrate`. This project does not install a fake `laravel` wrapper.

## Verification status

Previously verified on a physical Android ARM64 device using native Termux:

- The Laravel Rust framework library compiles natively.
- A test application compiles and runs.
- SQLite-backed migrations work.
- The application server starts on localhost.
- The homepage and `/up` return HTTP 200 after the required migrations.

Not yet verified:

- The GitHub Actions Android NDK cross-compilation workflow.
- The produced release bundle running on a physical Termux device.
- The release installer downloading and installing that bundle.
- Vite Plus production assets loading correctly from the packaged release.
- Authentication, queues, caches, uploads, mail and other full-stack features.
- Long-running server reliability under Android background-process limits.

Do not claim Android binary support until the CI cross-build passes and the installer/runtime test succeeds on a real device.

## Troubleshooting

- No release asset: check the Android ARM64 GitHub Actions workflow and GitHub Releases.
- Installer reports unsupported architecture: only 64-bit ARM is currently targeted.
- Missing database table: rerun the installed binary with `migrate` from the project root.
- Port already in use: choose another port with `PORT=8001`.
- Runtime failure: capture the complete output and include Android version and `uname -m`.

This is an experimental community adaptation, not an official Laravel project. The phone is a runtime/installer test target, not a build runner.
