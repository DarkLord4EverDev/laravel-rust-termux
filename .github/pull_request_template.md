## Summary

<!-- What problem does this PR solve? -->

## Changes

<!-- List the important implementation changes. Keep this focused. -->

## Verification

<!-- List exact commands and environments. Do not list checks that were not run. -->

- [ ] `cargo fmt --all -- --check` (when Rust files change)
- [ ] `cargo check --all-targets` (when Rust files change)
- [ ] `cargo test --all-targets` (when Rust behavior changes)
- [ ] `cargo clippy --all-targets -- -D warnings` (when Rust files change)
- [ ] `npm run types:check` (when frontend files change)
- [ ] `npm run check` (when frontend files change)
- [ ] `npm run build` (when frontend/build files change)
- [ ] Native Termux validation (when claiming Android/Termux behavior)

**Environment and results:**

<!-- Include OS/device, architecture, tool versions, commands, and concise results. -->

## Limitations / follow-up

<!-- What remains untested? Any known risks or follow-up work? -->

## Review checklist

- [ ] This PR addresses one focused task.
- [ ] I reviewed the complete diff and removed unrelated changes.
- [ ] No secrets, local data, or generated build artifacts are included.
- [ ] Documentation and compatibility claims match the evidence.
