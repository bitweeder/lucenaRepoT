# lucenaRepoT

The [Copier](https://copier.readthedocs.io/) template for Lucena projects. It writes the thin, per-repository side of [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows): caller workflows, a CMake skeleton that fetches the shared modules, a version file, and a settings script. The shared side (the reusable workflows, actions and CMake modules) stays in [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows), so most fixes reach every project without touching it again.

This repo template is mostly Claude-generated, but has been successfully evaluated, and is used everywhere internally. It can mostly be used externally, but has a number of Lucena-isms that haven’t been abstracted out, yet, and may require forking and editing to use it effectively until that work is done.

## Using it

You need Copier 9.6 or later (`pipx install copier`, or `pipx run copier …`).

**A new repository:**

```sh
copier copy gh:bitweeder/lucenaRepoT lucenaFoo
cd lucenaFoo && git init -b main && git add -A && git commit -m 'Start from `lucenaRepoT`'
```

**An existing repository:** run it in the repository, on a branch, then review the result before committing:

```sh
cd lucenaFoo && git switch -c adopt-template
copier copy gh:bitweeder/lucenaRepoT .
git status && git diff
```

Starter files are written only where they don’t exist, so the project’s own code and documents are left alone: the README, `AGENTS.md`, `.claude/CLAUDE.md`, `LICENSE.md`, `.gitignore`, `CMakeLists.txt`, `CMakePresets.json`, the version file, `.github/docs-only.txt`, `tools/pins.conf`, and everything under `include/`, `src/`, `tests/` and `docs/`. The rest is the template’s, and Copier asks before replacing any existing file:
- the caller workflows
- `.github/dependabot.yml`
- `cmake/LucenaBootstrap.cmake`
- `tools/settings/apply.sh`
- `tools/copier-update.sh`
- `tools/check-pins.sh`, when chosen
- `.gitattributes`
- `.shellcheckrc`
- `.clang-format`

An existing CMake project then needs its own `CMakeLists.txt` changes; the rendered skeleton for its [kind](#kind) is the reference (one can be rendered into a scratch directory). See [lucenaBAL](https://github.com/bitweeder/lucenaBAL) for an existing project that adopted the template: its template-owned files are exactly what its answers render, and its own files show the shared modules in a larger build.

**Later template changes:** `tools/copier-update.sh` in the project runs `copier update`, which merges them into its template-owned files, using the answers in `tools/.copier-answers.yml` (or `.copier-answers.yml` at the root, in a project set up before they moved). Copier itself reads only the root file unless it’s given `--answers-file`, which the script passes; its other arguments go to `copier update`. An update never adds, changes or restores a starter file, so one the project deleted stays deleted. To get starters that are missing, such as the `docs/` files after turning on `docs`, or ones a later template version added, run `copier recopy --answers-file tools/.copier-answers.yml` and keep what you want; it also resets the template’s own files to the template’s version. Fixes to the shared workflows and modules don’t need it: they arrive through the [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows) `v3` tag. CI always fetches the current one, and an existing build directory picks it up the next time it’s configured. Moving to a new lucenaWorkflows major version does: `workflows_ref` is a recorded answer, so a project made with `v2` changes it with `tools/copier-update.sh --data workflows_ref=v3`. Merge that before running its `tools/settings/apply.sh` again (see [v2 → v3](https://github.com/bitweeder/lucenaWorkflows/blob/main/README.md#versioning)).

**Community files:** the template ships no code of conduct or contributing guide. GitHub serves the account-wide defaults from [`bitweeder/.github`](https://github.com/bitweeder/.github) to every repository without its own; add one to the project only to override them.

**On GitHub, once the repository exists:**
1. Install the release GitHub App on the repository (see the [lucenaWorkflows README](https://github.com/bitweeder/lucenaWorkflows/blob/main/README.md) for creating it).
2. Run `tools/settings/apply.sh --dry-run`, then again without `--dry-run` after validating the output. It reads the repository’s visibility and the owner’s plan and sets up only what GitHub offers there (marked below), saying what it skips:
   - the [`version:*` labels](#version-labels)
   - the [standard rulesets](https://github.com/bitweeder/lucenaWorkflows/blob/main/README.md#settings-toolssettings): **Pull Requests Only** (nobody but the App pushes to the main branch, and only admins merge into it), **Merge Hygiene** (`CI Result` and signed commits, which bind admins too), **No force pushes or deletions** (nobody bypasses it), and **Release Tags** on `v*`. *Private: only with GitHub Pro, Team or Enterprise.*
   - when docs are on, Pages, with its URL `https://<owner>.github.io/<project_name>` as the website. *Private: skipped, because the site would be public. `docs.yml` never deploys a private repository’s docs, even if it has a site; run by hand, it builds them and uploads them as an artifact.*
   - the description (the `description` answer)
   - the settings every Lucena project shares: squash merges only; head branches deleted once merged; no wiki or Projects; Dependabot alerts and security updates; secret scanning with push protection (*private: only in an organization with GitHub Secret Protection*); and a read-only `GITHUB_TOKEN` by default that can’t approve pull requests (see the [lucenaWorkflows README](https://github.com/bitweeder/lucenaWorkflows/blob/main/README.md#public-and-private-repositories) for the full table and the options that turn each off)
   - the `release` environment, which only the main branch’s runs can use, and in it, with `--env-secret`, the App’s secrets `RELEASE_APP_CLIENT_ID` and `RELEASE_APP_PRIVATE_KEY`. Keep `--secret` for low-privilege tokens that CI needs on every branch. *Private: without GitHub Pro, Team or Enterprise, they become repository secrets, with a warning.*
3. Remove any classic branch protection the rulesets replace.
4. Leave “Require actions to be pinned to a full-length commit SHA” off in **Settings → Actions → General**: the rendered workflows run the [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows) GitHub Actions at its `v3` tag (see its [README](https://github.com/bitweeder/lucenaWorkflows/blob/main/README.md)).

**Changing visibility:** run `tools/settings/apply.sh --visibility public` (or `private`), which asks, makes the change, and applies what fits the new visibility: going public adds the rulesets, Pages and secret scanning a private repository went without, and CI starts running the tests by itself; going private unpublishes the Pages site. Changing it in GitHub’s settings works too: then run `tools/settings/apply.sh` again. `visibility.yml` opens an issue as a reminder when the repository is made public; nothing can notice a change to private. See [Changing visibility](https://github.com/bitweeder/lucenaWorkflows/blob/main/README.md#changing-visibility).

## Configuration

When run, Copier will request metadata from the user about the repo, which is then stored in `tools/.copier-answers.yml` and informs how the template is configured, both on initial installation and subsequent updates.

| Metadata | Meaning |
|---|---|
| `project_name`, `description`, `owner` | The project’s name (as used in `find_package`), a one-line description, and its GitHub owner. |
| `project_long_name` | The project’s full name, on the first line of every rendered file’s header comment, e.g. “Lucena Build Abstraction Library” for lucenaBAL. Defaults to `project_name`, which is right for most projects. Everything else (targets, paths, URLs, the README’s title) uses `project_name`. |
| `prefix`, `macro_prefix` | A short lowercase prefix for file names (`lfooVersion.hpp`) and its uppercase form for macros and CMake options (`LFOO_BUILD_DOCS`). |
| <a id="kind"></a>`kind` | `header-only`, `library` (compiled), `app`, or `none`: no C++, only versioning (a plain `VERSION` file), releases and rulesets. |
| `cxx_standard` | The C++ Standard to build with by default; `-DCMAKE_CXX_STANDARD=<n>` chooses another. From C++26 on, MSVC-style front ends get `/std:c++latest`, since they have no flag for it. From C++23 on, the project needs at least C++23 and MSVC 14.52. |
| `platforms` | The CI entries: macOS (Xcode), Ubuntu (GCC), Windows (MSVC), Windows (clang-cl). |
| `platform_macros` | Libraries: define `<MACRO_PREFIX>_TARGET_OS_*` and `_PACKAGING_API`, applied by the consumer’s configuration methodology, as [lucenaBAL](https://github.com/bitweeder/lucenaBAL) does. |
| `docs` | [Doxygen](https://www.doxygen.nl/) docs, published to GitHub Pages while the repository is public, and never while it’s private. |
| `develop_branches` | Run CI on every branch except the main one, so any pull request from the repository gets the `CI Result` check the ruleset requires, Dependabot’s included. To push without running it, put `[skip ci]` in the commit message, but a pull request can’t merge until its last commit has run it. A pull request from a fork never gets the check: push its branch to the repository and open one from there. When this is off, no check is required (`--no-checks`), so pull requests merge untested; to exclude more branches, change `develop.yml` in this template. |
| `default_bump` | What merging a pull request without a version label does: raise the patch number and release it, except for a docs-only change (`patch`, the default), or nothing (`none`). See [Version labels](#version-labels). |
| `ci_main_configure_args`, `ci_develop_configure_args`, `ci_extra_targets`, `ci_consumer_args` | Extra options for the CI build of a C++ project, usually all empty; see [CI options](#ci-options). |
| `ci_skip_tested_merges` | When a merge isn’t released, skip CI on the main branch if its files already passed on the pull request’s branch. On by default when `ci_main_configure_args` and `ci_develop_configure_args` are the same; see [Skipping tested merges](#skipping-tested-merges). |
| `ci_check_format` | Fail CI when a C++ file isn’t formatted as `.clang-format` says: it runs `format-dry` on the Ubuntu entry, with the clang-format version the style is written for. On by default; without the Ubuntu platform nothing checks it. Needs lucenaWorkflows v2.3.0 or later. |
| `ci_private_tests` | Run the CI build and tests automatically even while the repository is private. Off by default; see [Private repositories](#private-repositories). |
| `check_pins` | Add `tools/check-pins.sh`, which reports new releases of the tools a project pins, from the list in `tools/pins.conf`: versions written in a workflow or script, or ones it records for a build to read, with checksums. [docker-claude](https://github.com/bitweeder/docker-claude) uses it to keep an image’s tools current. Off by default. |
| `dependabot_cargo` | Have Dependabot update the project’s Rust crates, weekly and in one pull request; it needs a `Cargo.toml` at the root. The template’s CI doesn’t build Rust, so test an update before merging it. Off by default. |
| `hadolint` | Lint the project’s Dockerfiles with [hadolint](https://github.com/hadolint/hadolint), which reads its `.hadolint.yaml`. Needs lucenaWorkflows v2.1.0 or later. |
| `main_branch`, `copyright_holder`, `copyright_year`, `license` | As named; the license is NCSA, MIT or proprietary. |
| `release_app_id` | The release App’s numeric App ID, from its settings page (default `6029695`, the `lucena-release` App shared by Lucena projects), written into the settings script. (It’s the ID rather than the slug because a private App usually can’t be looked up by slug with `gh`’s own login.) |
| `workflows_ref` | The [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows) version to call (`v3`). The settings script needs v3 or later. |

### Version labels

A label on a pull request decides what merging it does to the version:

| Label | On merge |
|---|---|
| `version:major`, `version:minor`, `version:patch` | Raises that number. Once CI passes on the main branch, tags the commit `v<version>` and drafts a release with generated notes and the packages. |
| `version:none` | Nothing: the version stays as it is, so nothing is released. |
| none of them | What `default_bump` says: by default, the same as `version:patch`, except that a docs-only change does nothing; with `none`, nothing. |

So every version that passes CI has a tag, and another project can depend on it by that tag. If CI fails, there’s no tag; the next pull request that raises the version gets the next one. Any other `v*` tag pushed to a commit on the main branch, by `git` or by the **Release** workflow, drafts a release too. All of this needs lucenaWorkflows v2.6.0 or later, the release App, and its two secrets in the `release` environment.

### CI options

Four optional answers adjust how CI builds a C++ project. They change only the caller workflows, never a local build. Each may hold several lines, one option or target to a line, and an empty one leaves its input out.

| Answer | Use it to | Feeds this `cmake-matrix.yml` input |
|---|---|---|
| `ci_main_configure_args` | Pass CMake options when CI runs on the main branch and release tags, e.g. to turn on tests that are off by default: `-DLFOO_BUILD_SLOW_TESTS=ON` | `configure-args`, in `main.yml` |
| `ci_develop_configure_args` | The same for every other branch, which can test more or less than the main branch does: `-DLFOO_TEST_STANDARDS=20;23;26` | `configure-args`, in `develop.yml` |
| `ci_extra_targets` | Build targets that aren’t part of the default build (`EXCLUDE_FROM_ALL`) after the tests have run, so a failure there fails CI but doesn’t stop the tests: `lfooCompileChecks` | `extra-targets`, in both |
| `ci_consumer_args` | Pass CMake options to `tests/install`, the small project CI builds against the finished package to check that `find_package` works, e.g. a value it should verify: `-DLFOO_EXPECTED_API=X11` | `consumer-args`, in both |

A line may hold a CMake list (`17;20;23`), which stays one argument, and GitHub expressions such as `${{ vars.NAME }}` reach the workflow as written, so a repository variable can change what CI tests without a commit.

The prompts take several lines, but it’s easier to put them in a file and pass it with `--data-file`; the same option works with `tools/copier-update.sh`. lucenaBAL’s, as an example. Its feature-token tests are off by default. Other branches run them in four Standard modes, and the main branch in the newest alone unless a repository variable says otherwise:

```yaml
ci_main_configure_args: |
  -DLBAL_BUILD_FALSE_POSITIVE_TESTS=ON
  -DLBAL_FALSE_POSITIVE_TEST_STANDARDS=${{ vars.LBAL_FALSE_POSITIVE_TEST_STANDARDS || 'latest' }}
  -DLBAL_BUILD_FALSE_NEGATIVE_TESTS=ON
  -DLBAL_FALSE_NEGATIVE_TEST_STANDARDS=${{ vars.LBAL_FALSE_NEGATIVE_TEST_STANDARDS || 'latest' }}
ci_develop_configure_args: |
  -DLBAL_BUILD_FALSE_POSITIVE_TESTS=ON
  -DLBAL_FALSE_POSITIVE_TEST_STANDARDS=17;20;23;latest
  -DLBAL_BUILD_FALSE_NEGATIVE_TESTS=ON
  -DLBAL_FALSE_NEGATIVE_TEST_STANDARDS=17;20;23;latest
ci_extra_targets: lbalFalsePositiveProbes
ci_consumer_args: -DLBAL_EXPECTED_API=X11
ci_skip_tested_merges: true
```

### Private repositories

GitHub bills a private repository for its Actions minutes, so while a C++ project is private, its CI runs only the cheap jobs: lint, `CI Result`, version bumps, tags and draft releases. The build-and-test matrix runs only when someone starts `main.yml` or `develop.yml` by hand, so test locally before merging. Each run reads the visibility, so once the repository is public, the matrix runs by itself.

- **Releases:** every new version is still tagged and gets a draft release, but CI hasn’t tested it, and the draft has no packages. A project that fetches this one by its tag isn’t affected. To test the version and add the packages, run `main.yml` by hand on the tag before publishing the draft.
- **Docs:** `docs.yml` doesn’t run on a push. Run by hand, it uploads the docs as an artifact and never publishes them, since a Pages site is public even when its repository isn’t.

`ci_private_tests` turns the matrix back on for a private repository; it doesn’t affect the docs. All of this needs lucenaWorkflows v2.7.0 or later.

### Skipping tested merges

A pull request’s branch runs the same CI as the main branch, packages included. With `ci_skip_tested_merges`, the main branch doesn’t repeat it for a merge that leaves the version alone, when the merged files are identical to what passed on the branch. Everything else still runs: a merge after the main branch had moved on, a direct push, a manual run, and every new version before it’s tagged, since that run builds its packages.

- **`develop.yml` has to cover the main branch.** Both workflows use the same platforms, extra targets and packages, so only the configure options can differ. When they do, the answer defaults to no; say yes if the develop options test at least as much, as lucenaBAL’s do. Check again when you change them.

It needs lucenaWorkflows v2.4.0 or later.

## What it writes

For every kind:
- **`.github/workflows/`:**
  - `main.yml`: CI on the main branch and tags (lint, and the matrix for the C++ kinds), the tag for a release once they pass, and a draft release on a tag
  - `version.yml`: version bumps on merge, by [label](#version-labels)
  - `release.yml`: releasing a version by hand
  - `visibility.yml`: an issue saying to apply the settings again when the repository is made public
  - `develop.yml`, when chosen: the same CI on every other branch
  - `docs.yml`, when chosen: publishes a public repository’s docs, once for a merge and its version bump
- **`.github/`:** `docs-only.txt`, which lists the files whose changes skip the tests and the version bump, and `dependabot.yml`.
- **`tools/settings/apply.sh`:** applies the repository’s GitHub settings.
- **`tools/copier-update.sh`:** runs `copier update` with the project’s answers file.
- **`tools/.copier-answers.yml`:** Copier’s record of the answers.
- **`tools/check-pins.sh` and `tools/pins.conf`,** when chosen: the check for new tool releases, and the list of tools.
- **Repository files:** README, AGENTS.md, `.claude/CLAUDE.md` (which loads AGENTS.md), LICENSE.md, `.gitignore`, `.gitattributes`, and `.shellcheckrc` (which lets shellcheck follow sourced scripts).

The C++ kinds also get:
- **`CMakeLists.txt`:** uses [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows) for the project defaults, the compiler settings Lucena projects share (`LucenaFlagDefaults` and `LucenaTargetDefaults`), the generated version header, install rules and packages, the format targets, the file list for Xcode, [GoogleTest](https://github.com/google/googletest) and the install test.
- **`CMakePresets.json`:** `xcode` presets, which generate an Xcode project with those settings (`cmake --workflow --preset xcode-debug`).
- **`cmake/`:** `LucenaBootstrap.cmake` (fetches those modules), `Version.cmake` and the version header’s template.
- **Starter code and tests:** placeholder code, a [GoogleTest](https://github.com/google/googletest) test, and—for libraries—a `find_package` consumer in `tests/install/`.
- **Formatting:** `.clang-format`, lucenaBAL’s style.

Each rendered project passes its own tests, `format-dry`, and the check that configuring leaves its tracked files alone.

## Developing the template

Variables use `{= … =}` instead of Jinja’s `{{ … }}`, so GitHub’s `${{ … }}` expressions pass through; comments use `{## … ##}`, and blocks keep `{% … %}`. A file or directory whose name renders empty isn’t written, which is how kinds choose their files. `Self Test` (`.github/workflows/self-test.yml`) renders every kind with Copier, with the default answers and with others, lints the workflows and scripts (this repository’s own too), and builds, tests, packs and runs `format-dry` on the C++ kinds against lucenaWorkflows; `Template Result` is the check to require.

Merging a pull request releases it: once `Self Test` passes, the commit is tagged and a release drafted. It’s a patch release unless the pull request is labeled `version:minor` or `version:major`; `version:none` releases nothing. Unlike in a project, a docs-only change is released too, so give it `version:none` if it shouldn’t be. Tagging `main` by hand (`git tag -a vX.Y.Z`) drafts one too. Either way, `copier update` offers projects the newest tag right away, published or not.

## License

[University of Illinois/NCSA Open Source License](LICENSE.md). The license a project chooses applies to the files rendered into it.
