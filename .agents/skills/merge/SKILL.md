---
name: merge
description: >-
  Use only when the user explicitly asks to merge or land the current changes to
  origin/main; not for reviewing, preparing, waiting for checks, or installing
  skills.
disable-model-invocation: true
metadata:
  delta-action: land
---

# Merge the requested changes

Once triggered, complete the merge from the current working tree without asking
again; stop only on a real blocker or unclear scope. Never create a pull request
or merge commit, and never force-push.

## Project and destination

- `chen1plus/parchment`, remote `origin`
  (`https://github.com/chen1plus/parchment.git`), destination `origin/main`.
- The `Main Protection` ruleset on `main` requires linear history, forbids
  non-fast-forward updates and branch deletion, and has no bypassing role, so
  pushes must be ordinary fast-forwards.
- There is currently no CI workflow, required status check, or required review.

## 1. Confirm the scope and preserve unrelated work

Check the current state:

```sh
git status --short --branch
git diff --name-only
git diff --cached --name-only
git log --oneline origin/main..HEAD
```

- Commit only the files this request covers plus the PDFs this workflow regenerates
  (`jotting/example.pdf`, `jotting/example-en.pdf`); those PDFs are not unrelated
  changes.
- Preserve unrelated staged, unstaged, and untracked changes, including `.zed/` and
  `.agents/` skill files outside this request; never clear them with `git reset`,
  `git stash`, `git checkout`, `git clean`, or `git add -A`.
- If requested and unrelated changes share a file, or a local commit to push
  includes out-of-scope changes that cannot be split safely, stop and list the
  affected paths and commits.
- Stage the source files explicitly and review them before committing. If other
  changes are already staged, commit only the specified paths, then confirm the
  commit's file list.
- Keep the commit message brief; make no commits beyond this request.

## 2. Sync and rebase onto the latest main

```sh
git fetch origin
```

Confirm every commit in `origin/main..HEAD` belongs to this request. Rebase onto
the latest `origin/main` without merge commits; fast-forward if you are only behind
with no local commits. Never rewrite pushed remote history.

On conflicts:

- If the intended result is clear, resolve it, stage the resolved files, and
  continue with `GIT_EDITOR=true git rebase --continue`.
- If the intent is unclear or the fix could affect unrelated behavior, keep the
  current state, list the conflicting files and reasons, and ask the user.
- If unrelated uncommitted changes block the rebase, do not discard or overwrite
  them; stop and report.

After rebasing, confirm `origin/main` is an ancestor of `HEAD` and
`origin/main..HEAD` has no merge commits.

## 3. Recompile outdated example PDFs

Typst output is not reproducible, so always recompiling would churn binaries in
history. Rebuild a PDF only if its inputs differ from the commit that last touched
it. The inputs are its own `.typ` file plus the shared `jotting/lib.typ`,
`jotting/template/`, `jotting/images/`, and `jotting/typst.toml`. From the project
root:

```sh
src="jotting/lib.typ jotting/template jotting/images jotting/typst.toml"
for f in example example-en; do
  git diff --quiet $(git log -1 --format=%h -- jotting/$f.pdf) -- jotting/$f.typ $src \
    && echo "up to date: jotting/$f.pdf" || echo "outdated: jotting/$f.pdf"
done
```

If both are up to date, skip this step. Otherwise confirm `typst --version` matches
`[package].compiler` in `jotting/typst.toml` (`0.15.1`); if missing or different,
stop and report without installing anything or changing project settings. Then:

```sh
typst compile --root . jotting/example.typ jotting/example.pdf
typst compile --root . jotting/example-en.typ jotting/example-en.pdf
```

Recompile only the outdated PDFs, and both compilations must succeed; if one fails,
do not commit PDFs or push. Stage only the recompiled PDFs and commit them with
this request's source changes, then confirm the working tree holds only the original
unrelated changes.

## 4. Push and verify

Run `git fetch origin` again; if `origin/main` moved, rebase, resolve conflicts,
re-run the outdated check, commit any rebuilt PDFs, and re-check the history. Then
record the latest `origin/main` and push normally:

```sh
git push origin HEAD:main
```

Never use `--force`, `--force-with-lease`, a `+` refspec, or any other bypass. Do
not create a PR.

- If rejected because the remote moved, re-fetch, rebase, re-run the outdated
  check, commit any rebuilt PDFs, and verify again. If rejections persist,
  authentication fails, or a conflict is unclear, stop and report; never
  force-push.
- After a successful push, run `git ls-remote origin refs/heads/main` and confirm
  the remote `main` equals the pushed local `HEAD`.
- Confirm the pre-push remote `main` is an ancestor of the new remote `main`, with
  no merge commits between them.
- Do not clean up or commit the preserved unrelated work.

The merge is complete only when the remote `main` points at linear history
containing this change and any PDFs recompiled for it. Report the pushed commit,
which PDFs were recompiled (if any), and the verification results. If a blocker
stopped the merge, state clearly that nothing was merged, what the blocker is, and
what state was preserved.
