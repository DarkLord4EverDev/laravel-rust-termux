# Laravel Rust for Termux

A small Termux compatibility layer for the official Laravel Rust toolchain. It does not fork or replace Laravel's framework, application skeleton, CLI, or frontend packages.

> Experimental: the official Laravel CLI is currently published as a Linux ARM64 GNU binary, not an Android/Bionic binary. The installer uses Termux's glibc compatibility package and patches only the downloaded CLI executable. It never edits files inside `$PREFIX/glibc/lib`.

## Install

Run in Termux on Android ARM64:

~~~sh
curl -fsSL https://laravel-rust-termux.pages.dev/install | bash
~~~

The installer prepares the Termux toolchain, stages and verifies the official Laravel CLI release, patches its ELF interpreter/RPATH against the installed glibc compatibility runtime, then installs a scoped wrapper.

## Target workflow

The intended project workflow follows the official Laravel Rust guide:

~~~sh
laravel new my-app --rust
cd my-app
laravel migrate
npm run dev
npm run build
~~~

## Verified backend workflow

The currently verified Termux path is the Laravel CLI, SQLite migration flow, and Axum/Tokio backend server:

~~~sh
laravel new my-app --rust
cd my-app
laravel migrate
npm run dev:server
~~~

This starts the backend server without claiming that the Vite Plus frontend tooling is operational.
 
**Verification status:** the Laravel CLI commands, SQLite configuration/migrations, and Axum/Tokio backend server path (`npm run dev:server`) are verified working on Termux. **`npm run dev` and `npm run build` are not verified yet** because Vite Plus does not currently publish the Android native binding required by its frontend tooling. Do not treat the two frontend commands above as working until that binding is built, loaded, and tested on a physical Termux device.

After a successful Rust scaffold, the wrapper configures SQLite only when the generated `Cargo.toml` and `.env` are present and the manifest declares a PostgreSQL or SQLite database feature. It creates `storage/app` without replacing an existing database file. It also resolves `node_modules/.bin` symlinks and fixes shebangs only on script targets inside that project's `node_modules` tree.

## Commands

| Endpoint | Purpose |
| --- | --- |
| `/install` | Install prerequisites and the official Laravel CLI |
| `/upgrade` | Update Termux packages and atomically update the CLI |
| `/compile` | Optionally compile the official application skeleton natively for Android/Bionic |

~~~sh
curl -fsSL https://laravel-rust-termux.pages.dev/upgrade | bash
curl -fsSL https://laravel-rust-termux.pages.dev/compile | bash -s -- my-app
~~~

## Frontend limitation

Vite Plus currently does not publish an Android native binding. Consequently, this repository does not claim that `npm run dev` or `npm run build` works on Termux, and it does not install a renamed or unverified `.node` binary. See the upstream bundling notes: https://github.com/voidzero-dev/vite-plus/blob/main/packages/core/BUNDLING.md.

The Android binding workflow is intentionally outside this PR and will be considered separately only after its upstream loader/build path and physical-device validation are understood.

## Optional native Bionic build

The optional `/compile` endpoint (`compile.sh`) clones the official `laravel/rust` application skeleton, switches its Cargo database feature to SQLite, writes SQLite environment settings, installs the native `clang`, `make`, OpenSSL, `pkg-config`, and SQLite build dependencies, then runs `cargo build` with Termux's Bionic toolchain. It builds the **application skeleton, not the Laravel CLI**. This route is for users who want a pure Android/Bionic source build without the installer's glibc compatibility runtime or `patchelf`; it is separate from the normal CLI installer workflow.

## Safety

- No writes, replacements, or symlinks inside `$PREFIX/glibc/lib`.
- `LD_PRELOAD` and `LARAVEL_CLI_DISABLE_UPDATE` are scoped to the CLI child process.
- No global npm installs.
- Existing binaries and wrappers are backed up before replacement; updates are staged and tested before activation.
- Existing Git history is retained. This is an independent community project, not an official Laravel project.

## License

MIT. See LICENSE.md.
