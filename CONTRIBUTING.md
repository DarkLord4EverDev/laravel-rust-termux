# Contributing

Thanks for helping improve Laravel Rust Termux. This repository is an independent community fork focused on native Termux support. Keep changes small, understandable, tested, and honest about their compatibility status.

## Branch workflow

Protected development should never be used as a scratchpad.

- `0.x`: upstream baseline. Do not push project-specific changes here.
- `termux`: clean, reviewed integration branch. Changes arrive through pull requests from `dev/termux`.
- `dev/termux`: clean development integration branch. Changes arrive through pull requests from short-lived work branches.
- `work/<topic>` or `fix/<topic>`: create one short-lived branch from `dev/termux` for each task. Use `test/<topic>` for isolated experiments that may be discarded.
- `backup/termux-before-history-cleanup`: historical archive only. Do not develop on it.

Do not commit directly to `dev/termux` or `termux`. Do not mix unrelated tasks in one branch or pull request. If an experiment is inconclusive, keep it on its work branch and document what was learned; do not merge it just to preserve the work.

## Before changing code

1. Read `AGENTS.md`, the relevant documentation, and nearby implementation.
2. Confirm the exact framework and dependency versions in this repository. Do not assume Laravel PHP APIs apply to Laravel Rust.
3. State the problem, intended behavior, affected files, and how it will be verified.
4. Prefer the smallest change that solves the demonstrated problem. Avoid speculative refactors and unrelated formatting.

## Local quality checks

Run the checks relevant to the files changed. For Rust changes:

```sh
cargo fmt --all -- --check
cargo check --all-targets
cargo test --all-targets
cargo clippy --all-targets -- -D warnings
```

For frontend changes:

```sh
npm ci
npm run types:check
npm run check
npm run build
```

For shell scripts, run `bash -n` on changed scripts and exercise them in the intended environment. For Termux-specific behavior, test on native Termux where possible. A Linux CI build is not proof that an Android Bionic target works.

If a check cannot be run, say exactly which check was skipped and why. Never report an unrun check as passing. Record the device/OS, architecture, Rust version, and relevant command output for native Termux validation. Avoid destructive tests against real user data.

## Commits

Use one logical change per commit and a concise Conventional Commit-style subject:

- `feat(termux): add ...`
- `fix(termux): handle ...`
- `test(termux): cover ...`
- `docs(termux): explain ...`
- `chore(ci): validate ...`

Do not create commits for every keystroke. Before committing, inspect `git diff` and `git status`; remove generated files, secrets, local databases, build artifacts, and unrelated edits.

## Pull requests

Open a pull request from the task branch into `dev/termux`. Keep it focused and explain:

- What problem is being solved and why.
- What changed, including important design choices.
- Exact checks run and their results.
- What was not tested, known limitations, and any follow-up work.

Use a draft PR while the work is incomplete. Mark it ready only after the implementation is understandable, the diff is focused, and relevant checks have been run. Review the complete diff before merging. Prefer squash merging so the integration history remains easy to read.

Promote a coherent, tested set of changes from `dev/termux` to `termux` through a separate reviewed pull request. Do not promote unfinished experiments.

## Definition of done

A change is ready to merge only when:

- Its scope and intended behavior are clear.
- The diff contains no unrelated or generated noise.
- Relevant automated checks pass.
- Termux-specific claims are backed by native-device evidence, or clearly marked unverified.
- Limitations and skipped checks are disclosed.
- The commit and pull request explain the change accurately.

Mistakes discovered during development are normal. Fix them on the task branch, add a regression check when practical, and report the actual outcome. The goal is reliable progress, not pretending that every first attempt is perfect.
