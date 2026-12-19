---
name: release
description: >-
  Use only when the user explicitly asks to release Parchment; not for merging,
  bumping versions alone, or drafting notes without publishing. Bumps versions,
  drafts English release notes, waits for approval, then publishes the GitHub
  release.
disable-model-invocation: true
---

# Release Parchment

Bump the project and template versions, draft short English release notes, and
publish the GitHub release only after the user approves the draft. Before
approval: no tag, no push, no release.

## Project facts

- `chen1plus/parchment`, remote `origin`, branch `main`, GitHub releases on
  `vX.Y.Z` tags.
- `main` requires linear history; pushes must be fast-forwards, never force.
- Project version: the `--ref=tags/vX.Y.Z` default in `install-src.sh`.
  `install.sh` is generated with `argc --argc-build install-src.sh install.sh`;
  never edit it by hand.
- Template version: `<template>/typst.toml`, plus the matching
  `#import "@local/<name>:<version>"` in its `template/` files; both move
  together.

## 1. Check the starting point

```sh
git status --short --branch
git fetch origin
last=$(git tag --list 'v*' --sort=-v:refname | head -n1)
echo "last release: $last"
```

- Stop and report if the tree has unrelated changes, `HEAD` is not `main`, or
  `main` differs from `origin/main` (the merge skill lands changes first).
- Stop and report if `gh release view "$last"` fails, tags are missing, or the
  requested version is not greater than `$last`.

## 2. Decide the versions

Project version: the tag after `$last`; minor bump (`0.1.0` -> `0.2.0`) for
features, behaviour changes, or anything unclear, patch only for a fix-only
release; use the version the user names instead.

Template versions: compare each template folder with the last tag:

```sh
for m in */typst.toml; do
  dir=${m%/typst.toml}
  git diff --quiet "$last" -- "$dir" && echo "$dir: unchanged" || echo "$dir: changed"
done
```

- Bump a template only if its folder differs, using the same minor/patch rule;
  leave the others alone.
- Show every chosen version in the reply so the user can override it before
  approving.

## 3. Bump the versions

Set the `--ref` default in `install-src.sh`:

```sh
# @option --ref=tags/vX.Y.Z     Download reference from GitHub
```

Then regenerate `install.sh` and check it:

```sh
argc --argc-build install-src.sh install.sh
git diff --stat install-src.sh install.sh
grep -n 'tags/vX.Y.Z' install-src.sh install.sh
```

For each changed template, update `version` in its `typst.toml` and the matching
`@local/<name>:<old version>` import in its `template/` files (for example
`jotting/template/main.typ`). Leave `_argc_version` in `install.sh` alone: it is
generated and does not print the project version.

Confirm no stale old project version remains:

```sh
git grep -n "${last#v}" -- '*.sh' '*.toml' '*.typ' '*.md' ':!.agents'
```

Expect only the kept template versions and their matching imports. Review the
diff, then commit only the version files locally:

```sh
git add install-src.sh install.sh <changed>/typst.toml <changed>/template
git commit -m "Release vX.Y.Z"
```

One commit only; no tag, push, unrelated files, or notes file.

## 4. Draft the release notes and ask for approval

Write the draft in English, short and concrete: what users get and what to
install, from the changes since `$last` (diff and `git log`). One bullet per
user-visible change; skip internal churn, commit hashes, and file lists.

Start with `## Parchment X.Y.Z`, then one flat list: bullets for each changed
template prefixed with its name, then project-wide bullets prefixed with
`Installer` or `Project`:

```markdown
## Parchment 0.2.0

- Jotting: <user-visible change>
- Jotting: <user-visible change>
- Installer: <project-wide change>
```

The GitHub release title is `Parchment X.Y.Z`, matching existing releases.
Include the install command only if it changed or the user asks:

```sh
curl -fsSL https://go.ajarment.com/gh/parchment/install.sh | bash
```

Save the draft to a scratch file (`${DELTA_SCRATCH_DIR:-$TMPDIR}/release-notes.md`)
for `gh` to read later; never put it in the repository.

Reply with the draft, the bumped versions, and what is pending, then wait. Apply
the user's edits, re-checking the bump if a version changed; a different project
version means redoing steps 2-4.

## 5. Publish after approval

Only after the user approves the draft and versions:

```sh
git fetch origin
git log --oneline origin/main..HEAD
```

If `origin/main` moved, stop and report; no rebase, no force. Otherwise push the
fast-forward and confirm it:

```sh
git push origin HEAD:main
git ls-remote origin refs/heads/main
git rev-parse HEAD
```

Then publish from the pushed commit:

```sh
gh release create vX.Y.Z --target "$(git rev-parse HEAD)" \
  --title "Parchment X.Y.Z" --notes-file "$notes"
gh release view vX.Y.Z --json tagName,name,body,publishedAt
git ls-remote origin refs/tags/vX.Y.Z   # must be the pushed commit
```

Never use `--force`, `--force-with-lease`, a `+` refspec, or delete an existing
tag or release. If the push or release fails, stop and report.

Report the published version, the bumped templates, the notes that went out,
and the verification results. Without approval, state that nothing was pushed
or published and what local commit remains.
