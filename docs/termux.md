# Termux compatibility

## Project scope

This repository is an Android/Termux compatibility and installation layer for the official Laravel Rust development workflow. It is not a replacement CLI, framework, or bundled alternative development stack.

The one-command installer prepares the machine-level prerequisites. Laravel's own CLI creates and manages applications; the official framework and Vite Plus remain the application toolchain.

## Install prerequisites

    curl -fsSL https://laravel-rust-termux.pages.dev/install | bash

The installer uses Termux packages for:

- Rust and Cargo
- Node.js LTS and npm
- Git
- Clang, make, and pkg-config
- OpenSSL and SQLite development libraries

It does not clone an application skeleton, create a demo app, compile a sample application, or install a replacement laravel command.

## Official Laravel CLI status

Laravel distributes the CLI as platform-specific release binaries. Native Termux uses Android's Bionic libc and the aarch64-linux-android target. It cannot safely run the aarch64-unknown-linux-gnu asset.

The installer checks the latest official CLI release for an Android ARM64 asset. If one is published, it invokes Laravel's official installer. Otherwise it reports that the machine prerequisites are installed but the official CLI remains unavailable.

No CLI source repository has been identified for a native Termux build. Do not claim full Laravel workflow support until one of these paths is available and verified:

1. Laravel publishes an Android/Termux CLI asset; or
2. Laravel publishes the CLI source under terms that permit building and distributing a native Android binary.

## Vite Plus

Vite Plus is part of the official Laravel Rust frontend toolchain. It should be installed through each application's official package manifest and lockfile. The compatibility project must not replace it with another frontend runner.

The global Vite+ installer currently targets supported desktop Linux/macOS platforms; do not assume its Linux binaries run on Android. Validate the project-local npm dependencies on Termux before claiming frontend support.

## Target workflow

When the official CLI and frontend dependencies are verified on Termux:

    laravel --version
    laravel new example-app --rust
    cd example-app
    laravel migrate
    laravel dev

The target is to make this documented workflow work with minimal Android-specific differences.

## Verification status

The bootstrap installer was tested on a physical Android 15 ARM64 device running Termux. Rust/Cargo, Node.js/npm, Clang, SQLite, OpenSSL, and the other native prerequisites were detected successfully. The official CLI release check also completed successfully: Laravel CLI v0.5.2 did not publish an Android/Termux ARM64 asset, so the installer correctly declined to install a GNU/Linux binary or create a substitute command.

Verified separately on the same physical Android ARM64 device:

- Laravel Rust framework and application code can compile natively with Termux Rust.
- SQLite-backed migrations work.
- The application server starts and responds over localhost.

Not yet verified as a complete workflow:

- Official Laravel CLI installation and laravel new.
- Official Vite Plus frontend install, checks, and production build on Android.
- laravel dev orchestration on Termux.
- The full authentication, queue, cache, and database feature matrix.

These results must remain distinct: framework runtime success does not establish complete CLI/toolchain compatibility.
