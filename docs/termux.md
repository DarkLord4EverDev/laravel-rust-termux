# Native Termux guide

## Build and installation model

GitHub Actions builds the application for Android ARM64 using the runner's preinstalled Android NDK and Rust's `aarch64-linux-android` target. The frontend job installs the locked npm dependencies, runs its checks and builds production assets once. Those exact assets are passed to the Android build job and packaged with the application executable.

The Termux installer downloads and installs that release bundle. It does not install Rust, Clang, Node.js, npm, the Android SDK, or the NDK on your phone, and it does not compile anything locally.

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

The workflow `.github/workflows/ci.yml`:

1. Runs Rust formatting, Clippy and tests on GitHub-hosted Ubuntu.
2. Installs the locked frontend dependencies and runs typecheck, lint/format and production build.
3. Uploads the compiled frontend assets as a short-lived workflow artifact.
4. Reuses those exact assets in one Android ARM64 cross-compilation job.
5. Uses the runner's preinstalled Android NDK and Rust target `aarch64-linux-android`.
6. Verifies the executable is ELF64/AArch64 and requests Android's `/system/bin/linker64`.
7. Packages the executable, frontend assets and version metadata into one archive.
8. Uploads the archive for pull requests and branch builds.
9. On a matching version tag (`vX.Y.Z` matching `Cargo.toml`), downloads that same archive in a separate job, generates `SHA256SUMS`, and publishes a GitHub Release.

There is no Android emulator in the build pipeline. An emulator runs Android userspace but does not reproduce Termux's package prefix, shell, filesystem layout or runtime libraries. CI therefore verifies the target binary statically; actual compatibility must be confirmed on a physical Termux installation.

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

- The consolidated GitHub Actions Android NDK cross-compilation workflow.
- The produced release bundle running on a physical Termux device.
- The release installer downloading and installing that bundle.
- Vite Plus production assets loading correctly from the packaged release.
- Authentication, queues, caches, uploads, mail and other full-stack features.
- Long-running server reliability under Android background-process limits.

Do not claim Android binary support until the CI cross-build passes and the installer/runtime test succeeds on a real device.

## Troubleshooting

- No release asset: check the CI workflow and GitHub Releases.
- Installer reports unsupported architecture: only 64-bit ARM is currently targeted.
- Missing database table: rerun the installed binary with `migrate` from the project root.
- Port already in use: choose another port with `PORT=8001`.
- Runtime failure: capture the complete output and include Android version and `uname -m`.

This is an experimental community adaptation, not an official Laravel project. The phone is a runtime/installer test target, not a build runner.
