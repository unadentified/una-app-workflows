# una-app-workflows

Two things for UNA Watch app repositories:

- **`.github/workflows/app.yml`** — the reusable build: pinned SDK fetched by commit, the
  LVGL submodule, the arm toolchain downloaded, the repository's own tests, then the build.
  Callers keep their triggers and their release jobs.
- **`skeleton/` + `new-app.sh`** — a kickstarter. A detached copy of fahrplan taken while it
  worked on hardware, and a script that starts a repository from it.

## Kickstart an app

```
./new-app.sh myslug "My App" 0123456789ABCDEF ~/projects/una-myslug
```

That copies the skeleton, renames the CMake directory and rewrites the identity
(`APP_NAME`, `APP_USER_NAME`, `APP_ID`, `APP_FILE_NAME`, and the manifest). The result
builds as it stands — no delete-first step, no gaps to fill before the first compile.

## Why fahrplan

Because it runs on the watch. openGym was scaffolded by hand, differed from a working app in
several small ways, and rebooted the watch on launch; each difference then had to be hunted
one at a time. The skeleton is a copy, not a reinterpretation, and it carries no fork link:
it does not track fahrplan, and fahrplan moving does not change it.

## Replacing the skeleton's subject

The skeleton still contains fahrplan's screens and domain code, because a skeleton that only
compiles after you delete things is a skeleton with a tripwire. Replace one screen at a time
and build after each; delete each screen as it is replaced, not before.

## Gates

- `bash tools/build-all.sh` — arm build, `.uapp` in `app/Output/`
- `bash tools/test-all.sh` — host suites under `app/Tests/Host`
- CI: `.github/workflows/release.yml` in a generated repository builds through `app.yml`,
  publishes a moving prerelease of `main` with the artifact's sha256 in the notes, and a real
  release on a `v*` tag.

## Rules from being burned

- `APP_TYPE` is the install folder and the launcher list: `Activity` for workouts, `Utility`
  for tools, `Glance`, `Clockface`.
- The boot path is where a message-layout mismatch kills the watch. No startup diagnostics
  that ask the kernel for things.
- Panel names are ASCII `0x20–0x7E`; anything else arrives for a font that cannot draw it.
- A build that has not been installed on a watch is a hypothesis, not a result.
