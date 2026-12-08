# Laravel Rust for Termux

A small Termux compatibility layer for the official Laravel Rust toolchain. It does not fork or replace Laravel's framework, application skeleton, CLI, or frontend packages.

> Experimental: the official Laravel CLI is currently published as a Linux ARM64 GNU binary, not an Android/Bionic binary. The installer uses Termux's glibc compatibility package and patches only the downloaded CLI executable. It never edits files inside PREFIX/glibc/lib.

## Install

Run in Termux on Android ARM64:

~~~sh
curl -fsSL https://laravel-rust-termux.pages.dev/install | bash
~~~

The installer prepares the Termux toolchain, stages and verifies the official Laravel CLI release, patches its ELF interpreter/RPATH against the installed glibc compatibility runtime, then installs a scoped wrapper.

## Usage

~~~sh
laravel --version
laravel new my-app --rust
cd my-app
laravel migrate
laravel dev
~~~

After a successful Rust project scaffold, the wrapper switches the generated application's database feature from PostgreSQL to SQLite and writes the Termux-friendly SQLite URL. It also fixes shebangs on regular executable files under node_modules/.bin when termux-fix-shebang is available.

## Commands

| Endpoint | Purpose |
| --- | --- |
| /install | Install prerequisites and the official Laravel CLI |
| /upgrade | Update Termux packages and atomically update the CLI |
| /compile | Clone the official Laravel Rust application skeleton and compile it natively with Bionic |

~~~sh
curl -fsSL https://laravel-rust-termux.pages.dev/upgrade | bash
curl -fsSL https://laravel-rust-termux.pages.dev/compile | bash -s -- my-app
~~~

## Frontend limitation

Vite Plus currently does not publish an Android native binding. The official release bundler also does not include Android in its shipped native-binding targets. Consequently, this repository does not claim that npm run dev or npm run build works on Termux yet, and it does not install a renamed or unverified .node binary. See the upstream bundling notes: https://github.com/voidzero-dev/vite-plus/blob/main/packages/core/BUNDLING.md.

The Android binding workflow is intentionally not enabled until the upstream loader/build path can be implemented and verified on a physical Termux device.

## Safety

- No writes, replacements, or symlinks inside PREFIX/glibc/lib.
- LD_PRELOAD and LARAVEL_CLI_DISABLE_UPDATE are scoped to the CLI child process.
- No global npm installs.
- Existing binaries and wrappers are backed up before replacement; updates are staged and tested before activation.
- Existing Git history is retained. This is an independent community project, not an official Laravel project.

## Native Bionic build

The optional /compile endpoint clones the official laravel/rust application skeleton, switches its Cargo database feature to SQLite, writes the SQLite environment settings, and runs cargo build with Termux's native toolchain. It does not build the closed-source Laravel CLI.

## License

MIT. See LICENSE.md.
