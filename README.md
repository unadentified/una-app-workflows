# una-app-workflows

The build recipe for UNA Watch app repositories, in one reusable workflow.

UNA apps are not ordinary CMake projects: the toolchain lives in a container under `/opt/st`,
is not executable as packaged, and is not on `PATH`; `cmake` is not in that container at all;
the SDK has to be checked out at the right commit with an LVGL submodule; and the packer needs
pyelftools and Pillow before it will package anything. Each of those has cost a red run at
least once, and none of it is guessable from the repository.

## Using it

```yaml
name: release
on:
  push: { tags: ['v*'] }
  pull_request: { branches: [main] }
  workflow_dispatch:

jobs:
  build:
    uses: unadentified/una-app-workflows/.github/workflows/app.yml@main
    with:
      sdk_ref: 052cff86176f7cc712261bb37361f6e705b2414b
      build_command: bash tools/build-all.sh
      test_command: bash tools/test.sh        # optional
      artifact_paths: |
        opengym/Output/*.uapp

  release:
    needs: build
    if: startsWith(github.ref, 'refs/tags/v')
    runs-on: ubuntu-latest
    permissions: { contents: write }
    steps:
      - uses: actions/download-artifact@634f93cb2916e3fdff6788551b99b062d0335ce0  # v5
        with: { name: app, path: dist }
      - env: { GH_TOKEN: '${{ github.token }}' }
        run: |
          gh release view "$GITHUB_REF_NAME" >/dev/null 2>&1 || gh release create "$GITHUB_REF_NAME" --generate-notes
          gh release upload "$GITHUB_REF_NAME" dist/*.uapp --clobber
```

`test_command` runs on a plain runner with the same pinned SDK available as `$UNA_SDK`; leave
it empty if the repository has no tests that a command can run.

## What it guarantees

- The SDK is pinned by commit and fetched by that commit. `git clone --branch <sha>` does not
  work — `--branch` takes a ref name — and a branch name in its place means two builds of one
  tag can differ.
- The LVGL submodule is checked out; without it an LVGL app cannot even configure.
- The packer's Python dependencies are installed; without them the build links and then dies
  at packaging with "No module named 'elftools'".
- Package installs run after `apt-get update` in the same step, because a reused runner's
  package lists are stale.

## What it does not do

Signatures, rulesets, release notes and store uploads stay in each repository's own release
job — they are policy, not build recipe. See `una-fahrplan` for a repository that also records
the hashes of its inputs.
