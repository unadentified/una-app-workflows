# The app skeleton

Two things live here:

- `new-app.sh` — starts a repository from the skeleton that is known to launch on a watch.
- `template/` — the identity files that get rewritten, kept side by side so the shape is
  readable without cloning anything.

## Why it is fahrplan

Because fahrplan runs on the watch today. openGym was scaffolded by hand, differs from a
working app in several small ways, and reboots the watch on launch; each of those
differences then has to be hunted one at a time. Copy first, diverge later, and every
difference is a decision rather than an accident.

## Starting a repository

```
./new-app.sh myslug "My App" 0123456789ABCDEF ~/projects/una-myslug
```

It clones fahrplan at `FAHRPLAN_REF` (default `main`), drops fahrplan's own subject — the
programme feed, the bridge, the docs, the render scripts — renames the CMake directory and
rewrites the identity: `APP_NAME`, `APP_USER_NAME`, `APP_ID`, `APP_FILE_NAME`, and the
manifest's `name`, `id` and `binary`.

The result builds as it stands. That matters: a skeleton that only compiles after you
delete something is a skeleton with a landmine in it.

## What is worth copying, and what is not

Copy and keep:

- the `APP_*` block and the include order in the CMakeLists — `una-app.cmake` sets the
  toolchain before `project()`, and reordering it compiles and then misbehaves;
- the service's message loop, the GUI entry (`una_lvgl_app_init`) and the screen manager;
- `tools/build-all.sh` and `tools/test-all.sh`, because CI runs exactly those;
- `app/app-manifest.json` — a repository without it cannot be published.

Do not copy: fahrplan's screens, its schedule code, its feed job in CI. They are fahrplan's
subject. Replace them one screen at a time, building after each.

## Rules learned the hard way

- `APP_TYPE` is the folder the app is installed into and the list the launcher shows it
  under: `Activity` for workout apps, `Utility` for tools, `Glance`, `Clockface`.
- The boot path is where a message-layout mismatch kills the watch. Do not add diagnostics
  that ask the kernel for things at startup.
- Names for the panel are ASCII `0x20–0x7E`; anything else arrives for a font that cannot
  draw it.
- A build that has not been installed on a watch is a hypothesis, not a result.
