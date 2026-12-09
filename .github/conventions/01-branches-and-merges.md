# Branches and merges

## Rules

- `upstream` follows Mesa's `main` and has no other commits.
- `main` is the default branch. Upstream files change on `main` only through merges, through copied
  KosmicKrisp commits and through commits that a person would also send to Mesa.
- Phorus Group's own files are `.github/` apart from `.github/copilot-instructions.md` and
  `.github/workflows/macos.yml`, which are Mesa's.
- A merge of Mesa is one pull request from `merge/<upstream tag>` to `main`, made with
  `git merge <upstream tag>`. Its commit message lists each conflict and how it was fixed.
- A merge is done when the build and `meson test` pass and vkd3d-proton creates a device on the
  reference Mac.
- Commits copied from another repository keep their author, author date and message. The commits
  of Mach9's `macos-patched` branch are MIT, the licence of KosmicKrisp.
- Mesa's `AGENTS.md` keeps agents out of some folders. No change is made there.
