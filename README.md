# lucenaRepoT

The [Copier](https://copier.readthedocs.io/) template for Lucena projects. It writes the thin, per-repository side of [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows): caller workflows, a CMake skeleton that fetches the shared modules, a version file, and a settings script. The shared side (the reusable workflows, actions and CMake modules) stays in [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows), so most fixes reach every project without touching it again.

This repo template is Claude-generated from a fully-tested repo. It’s still being evaluated, and is very likely not ready for general use.

## Using it

You need Copier 9.4 or later (`pipx install copier`, or `pipx run copier …`).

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

Starter files are written only where they don’t exist, so the project’s own code and documents are left alone: the README, `AGENTS.md`, `.claude/CLAUDE.md`, `LICENSE.md`, `.gitignore`, `CMakeLists.txt`, the version file, `.github/docs-only.txt`, and everything under `include/`, `src/`, `tests/` and `docs/`. The rest is the template’s, and Copier asks before replacing any existing file:
- the caller workflows
- `.github/dependabot.yml`
- `cmake/LucenaBootstrap.cmake`
- `tools/settings/apply.sh`
- `tools/copier-update.sh`
- `.gitattributes`
- `.clang-format`

An existing CMake project then needs its own `CMakeLists.txt` changes; the rendered skeleton for its [kind](#kind) is the reference (one can be rendered into a scratch directory). See [lucenaBAL](https://github.com/bitweeder/lucenaBAL) for a project that adopted [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows) by hand.

**Later template changes:** `tools/copier-update.sh` in the project runs `copier update`, which merges them into its template-owned files, using the answers in `tools/.copier-answers.yml` (or `.copier-answers.yml` at the root, in a project set up before they moved). Copier itself reads only the root file unless it’s given `--answers-file`, which the script passes; its other arguments go to `copier update`. Fixes to the shared workflows and modules don’t need it: they arrive through the [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows) `v2` tag. Moving to a new lucenaWorkflows major version does: `workflows_ref` is a recorded answer, so a project made with `v1` changes it with `tools/copier-update.sh --data workflows_ref=v2`.

**Community files:** the template ships no code of conduct or contributing guide. GitHub serves the account-wide defaults from [`bitweeder/.github`](https://github.com/bitweeder/.github) to every repository without its own; add one to the project only to override them.

**On GitHub, once the repository exists:**
1. Install the release GitHub App on the repository (see the [lucenaWorkflows README](https://github.com/bitweeder/lucenaWorkflows/blob/main/README.md) for creating it).
2. Run `tools/settings/apply.sh --dry-run`, then again without `--dry-run` after validating the output. It reads the repository’s visibility and the owner’s plan and sets up only what GitHub offers there (marked below), saying what it skips:
   - the `version:*` labels
   - the standard rulesets: **Merge Hygiene** (signed commits, `CI Result`, a pull request with an approval; the App and admins bypass it), **No force pushes or deletions** (nobody bypasses it), and **Release Tags** on `v*`. *Private: only with GitHub Pro, Team or Enterprise.*
   - when docs are on, Pages, with its URL `https://<owner>.github.io/<project_name>` as the website. *Private: skipped, because the site would be public; `--private-pages` publishes it anyway (paid plans only). The docs are still built in CI and uploaded as an artifact.*
   - the description (the `description` answer)
   - the settings every Lucena project shares: head branches deleted once merged; no wiki or Projects; Dependabot alerts and security updates; secret scanning with push protection (*private: only in an organization with GitHub Secret Protection*); and a read-only `GITHUB_TOKEN` by default that can’t approve pull requests (see the [lucenaWorkflows README](https://github.com/bitweeder/lucenaWorkflows/blob/main/README.md#public-and-private-repositories) for the full table and the options that turn each off)
   - with `--secret`, the App’s secrets `RELEASE_APP_CLIENT_ID` and `RELEASE_APP_PRIVATE_KEY`
3. Remove any classic branch protection the rulesets replace.
4. Leave “Require actions to be pinned to a full-length commit SHA” off in **Settings → Actions → General**: the rendered workflows run the [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows) GitHub Actions at its `v2` tag (see its [README](https://github.com/bitweeder/lucenaWorkflows/blob/main/README.md)).

**Changing visibility:** run `tools/settings/apply.sh --visibility public` (or `private`), which asks, makes the change, and applies what fits the new visibility: going public adds the rulesets, Pages and secret scanning a private repository went without; going private unpublishes the Pages site. Changing it in GitHub’s settings works too: then run `tools/settings/apply.sh` again. `visibility.yml` opens an issue as a reminder when the repository is made public; nothing can notice a change to private. See [Changing visibility](https://github.com/bitweeder/lucenaWorkflows/blob/main/README.md#changing-visibility).

## Configuration

When run, Copier will request metadata from the user about the repo, which is then stored in `tools/.copier-answers.yml` and informs how the template is configured, both on initial installation and subsequent updates.

| Metadata | Meaning |
|---|---|
| `project_name`, `description`, `owner` | The project’s name (as used in `find_package`), a one-line description, and its GitHub owner. |
| `prefix`, `macro_prefix` | A short lowercase prefix for file names (`lfooVersion.hpp`) and its uppercase form for macros and CMake options (`LFOO_BUILD_DOCS`). |
| <a id="kind"></a>`kind` | `header-only`, `library` (compiled), `app`, or `none`: no C++, only versioning (a plain `VERSION` file), releases and rulesets. |
| `cxx_standard` | The C++ Standard. From C++26 on, MSVC-style front ends get `/std:c++latest`, since MSVC has no later mode. |
| `platforms` | The CI entries: macOS (Xcode), Ubuntu (GCC), Windows (MSVC), Windows (clang-cl). |
| `platform_macros` | Libraries: define `<MACRO_PREFIX>_TARGET_OS_*` and `_PACKAGING_API`, applied by the consumer’s configuration methodology, as [lucenaBAL](https://github.com/bitweeder/lucenaBAL) does. |
| `docs` | [Doxygen](https://www.doxygen.nl/) docs, published to GitHub Pages. |
| `develop_branches` | Run CI on `develop…` and `<name>/develop…` branches. |
| `hadolint` | Lint the project’s Dockerfiles with [hadolint](https://github.com/hadolint/hadolint), which reads its `.hadolint.yaml`. Needs lucenaWorkflows v2.1.0 or later. |
| `main_branch`, `copyright_holder`, `copyright_year`, `license` | As named; the license is NCSA, MIT or proprietary. |
| `release_app_id` | The release App’s numeric App ID, from its settings page (default `6029695`, the `lucena-release` App shared by Lucena projects), written into the settings script. (It’s the ID rather than the slug because a private App usually can’t be looked up by slug with `gh`’s own login.) |
| `workflows_ref` | The [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows) version to call (`v2`). |

## What it writes

For every kind:
- **`.github/workflows/`:**
  - `main.yml`: CI on the main branch and tags (lint, and the matrix for the C++ kinds), and a draft release on a tag
  - `version.yml`: version bumps on merge
  - `release.yml`: cutting a release
  - `visibility.yml`: an issue saying to apply the settings again when the repository is made public
  - `develop.yml` and `docs.yml`, when chosen
- **`.github/`:** `docs-only.txt`, which lists the files whose changes skip the tests and the version bump, and `dependabot.yml`.
- **`tools/settings/apply.sh`:** applies the repository’s GitHub settings.
- **`tools/copier-update.sh`:** runs `copier update` with the project’s answers file.
- **`tools/.copier-answers.yml`:** Copier’s record of the answers.
- **Repository files:** README, AGENTS.md, `.claude/CLAUDE.md` (which loads AGENTS.md), LICENSE.md, `.gitignore` and `.gitattributes`.

The C++ kinds also get:
- **`CMakeLists.txt`:** uses [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows) for the project defaults, the generated version header, install rules and packages, the format targets, [GoogleTest](https://github.com/google/googletest) and the install test.
- **`cmake/`:** `LucenaBootstrap.cmake` (fetches those modules), `Version.cmake` and the version header’s template.
- **Starter code and tests:** placeholder code, a [GoogleTest](https://github.com/google/googletest) test, and—for libraries—a `find_package` consumer in `tests/install/`.
- **Formatting:** `.clang-format`, lucenaBAL’s style.

Each rendered project passes its own tests, `format-dry`, and the check that configuring leaves its tracked files alone.

## Developing the template

Variables use `{= … =}` instead of Jinja’s `{{ … }}`, so GitHub’s `${{ … }}` expressions pass through; comments use `{## … ##}`, and blocks keep `{% … %}`. A file or directory whose name renders empty isn’t written, which is how kinds choose their files. `Self Test` (`.github/workflows/self-test.yml`) renders every kind with Copier, with the default answers and with others, lints the workflows and scripts (this repository’s own too), and builds, tests, packs and runs `format-dry` on the C++ kinds against lucenaWorkflows; `Template Result` is the check to require.

Release by tagging `main` (`git tag -a vX.Y.Z`); `copier update` offers projects the newest tag.

## License

[University of Illinois/NCSA Open Source License](LICENSE.md). The license a project chooses applies to the files rendered into it.
