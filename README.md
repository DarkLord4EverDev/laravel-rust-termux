# Laravel Rust for Termux

A community adaptation of the Laravel Rust application skeleton for native development on Android through Termux. The goal is to compile and run Laravel Rust applications directly on Android without a proot Linux distribution.

> This is an independent, experimental community fork. It is not an official Laravel project.

## Current status

The Laravel Rust framework library and a test application have already compiled and run on a physical Android ARM64 device. The current branch adds a reproducible build path for the complete application skeleton; its release-mode build and Vite Plus frontend build still need a fresh on-device verification.

## Build on Termux

    pkg update
    pkg install git
    git clone --branch feat/native-termux-app-build https://github.com/DarkLord4EverDev/laravel-rust-termux.git
    cd laravel-rust-termux
    bash scripts/termux-install.sh

The installer uses Termux packages and Cargo to compile the framework dependency into the application binary. It also attempts to install the application's official npm dependencies and build the frontend. Set `SKIP_FRONTEND=1` to test the Rust backend separately.

Start the application:

    bash scripts/termux-start.sh

## Important distinction

Laravel Rust is a framework library, not a standalone executable. The application skeleton is compiled into the server binary. Laravel's separate CLI currently has no published Android ARM64 asset, so this project does not install a GNU/Linux binary or invent a replacement `laravel` command. Use the application's Cargo commands (for example, `cargo run -- migrate`) when the official CLI is unavailable.

## Requirements

- Termux on Android.
- ARM64 is the currently tested architecture.
- Network access for Cargo and npm dependencies.
- Sufficient free storage for Rust build artifacts and frontend dependencies.

## Documentation

See [docs/termux.md](docs/termux.md) for the build process, compatibility status and troubleshooting.

## Upstream

- [Laravel Rust application skeleton](https://github.com/laravel/rust)
- [Laravel Rust framework](https://github.com/laravel/rust-framework)

Framework changes should remain upstream unless testing demonstrates a framework-level Android incompatibility.

## License

This fork retains the upstream project's license and notices. See [LICENSE](LICENSE).
