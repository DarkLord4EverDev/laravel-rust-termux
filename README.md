# Laravel Rust for Termux

A community adaptation of the Laravel Rust application skeleton for native development on Android through Termux. Android binaries are cross-compiled by GitHub Actions using the Android NDK; the phone is the installation and runtime target.

> This is an independent, experimental community fork. It is not an official Laravel project.

## Install

Once an Android ARM64 release has been published:

    curl -fsSL https://laravel-rust-termux.pages.dev/install | bash

The installer downloads the CI-built Android binary and frontend assets from GitHub Releases, prepares the runtime environment, creates the application configuration and runs migrations. It does not compile on your phone.

## Build pipeline

The `.github/workflows/ci.yml` workflow runs Rust and frontend checks, builds the frontend assets once, then passes those assets to a single Android ARM64 cross-compilation job. The Android job uses the runner's preinstalled NDK, verifies the AArch64 ELF and Bionic linker, and uploads one release bundle. On matching version tags (`v*`), a separate job publishes that exact artifact and its SHA-256 checksum.

Pull requests receive the same Android cross-build artifact without publishing a release. No Android emulator is used: emulator execution does not reproduce the Termux environment. The resulting binary still needs installation and runtime verification on a physical Termux device.

The output is a Bionic-compatible Android ARM64 build, not a GNU/Linux ARM64 executable.

## Important distinction

Laravel Rust is a framework library compiled into the application server binary. Laravel's separate CLI is a different tool; the official CLI release checked for this project does not publish an Android ARM64 asset. This project does not install a GNU/Linux CLI binary or invent a replacement `laravel` command. Use the application's own commands or Cargo during development when the separate CLI is unavailable.

## Status

The framework and a test application have previously compiled and run on a physical Android ARM64 device. The GitHub Actions cross-compilation pipeline and release installer still require CI and device verification. The optional installation-comparison workflow tests the official CLI on Linux only; it does not claim to validate Termux. See [docs/termux.md](docs/termux.md) for details.

## Upstream

- [Laravel Rust application skeleton](https://github.com/laravel/rust)
- [Laravel Rust framework](https://github.com/laravel/rust-framework)

Framework changes should remain upstream unless testing demonstrates a framework-level Android incompatibility.

## License

This fork retains the upstream project's license and notices. See [LICENSE](LICENSE).
