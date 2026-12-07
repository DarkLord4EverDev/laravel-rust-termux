# Laravel Rust for Termux

A community adaptation of the Laravel Rust application skeleton for native development in Termux on Android. The goal is to build and run the application directly on Android without a proot Linux distribution.

> This is an independent, experimental community fork. It is not an official Laravel project.

## Current status

The framework and application skeleton have been compiled and the basic HTTP + SQLite runtime has been exercised on a physical Android ARM64 device running Termux. See docs/termux.md for tested scope and known gaps.

## Quick start

Run the hosted installer from Termux:

    curl -fsSL https://laravel-rust-termux.pages.dev/install | bash

The installer lets you use a published Android ARM64 binary or compile on-device with Cargo. If no compatible release asset exists, it falls back to on-device compilation.

Or clone and install manually:

    git clone --branch termux https://github.com/DarkLord4EverDev/laravel-rust-termux.git
    cd laravel-rust-termux
    bash scripts/termux-check.sh
    bash scripts/termux-install.sh

Start the server with bash scripts/termux-start.sh. It binds to localhost by default.

## Requirements

- Android with Termux installed from a supported source.
- A 64-bit ARM device is the currently tested target.
- Network access for cloning and downloading Cargo dependencies.
- Sufficient free storage for Rust dependencies and build artifacts when compiling locally.

## Documentation

- Native Termux installation, compatibility, and troubleshooting: docs/termux.md

## Upstream

- Laravel Rust application skeleton: https://github.com/laravel/rust
- Laravel Rust framework: https://github.com/laravel/rust-framework

Framework changes are intentionally kept upstream unless testing demonstrates a framework-level Android incompatibility.

## License

This fork retains the upstream project's license and notices. See LICENSE.