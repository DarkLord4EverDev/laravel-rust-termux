# Laravel Rust for Termux

A community compatibility layer for running the official Laravel Rust development workflow natively in Termux on Android.

This project does not replace Laravel's CLI, framework, Rust toolchain, Node.js, npm, or Vite Plus. Its job is to prepare Termux, identify Android-specific gaps, and contribute compatibility fixes upstream where possible.

> This is an independent, experimental community project. It is not an official Laravel project.

## Install prerequisites

Run this from Termux:

    curl -fsSL https://laravel-rust-termux.pages.dev/install | bash

The installer prepares the native development prerequisites: Rust/Cargo, Node.js LTS/npm, Git, Clang, build utilities, OpenSSL, and SQLite libraries.

## Official CLI availability

The official Laravel CLI is distributed separately from the framework. Laravel's current release assets do not include an Android/Termux (Bionic) build. The Linux ARM64 GNU binary is not interchangeable with an Android binary.

The installer checks for an official Android ARM64 release asset. It will use Laravel's official installer if that asset becomes available. It will not install a fake laravel command or substitute an incompatible Linux binary.

Until Laravel publishes an Android CLI build or its CLI source becomes available for a native Termux build, the complete official workflow cannot be claimed as supported.

## Target workflow

Once the official CLI supports Android, the intended workflow is the documented Laravel Rust workflow:

    laravel --version
    laravel new example-app --rust
    cd example-app
    laravel migrate
    laravel dev

New applications use the official Laravel Rust framework and the frontend dependencies selected by Laravel, including Vite Plus. This project should not maintain parallel versions of those tools.

## Compatibility work

- Keep Android-specific changes isolated and removable when upstream support lands.
- Prefer Termux packages and official upstream installers.
- Never treat aarch64-unknown-linux-gnu as equivalent to aarch64-linux-android.
- Verify changes on a physical Android device running Termux.
- Send generally useful fixes to the upstream Laravel repositories.

## Upstream

- Laravel Rust framework: https://github.com/laravel/rust-framework
- Laravel Rust application skeleton: https://github.com/laravel/rust
- Official Laravel CLI releases: https://github.com/laravel/cli-releases

## License

See LICENSE.md. Upstream notices and licensing are retained.
