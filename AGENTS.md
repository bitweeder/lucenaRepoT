# AGENTS.md

This file provides guidance to coding agents when working with code in this repository.

## What this is

A Copier template (`copier.yml`, with the files to render in `template/`) for Lucena projects; `README.md` explains its use and every question. It writes the per-repository callers of [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows), which holds the reusable workflows, actions and CMake modules; behaviour belongs there, and this template only wires it up. A change to a lucenaWorkflows input or module usually needs a matching change here, and lucenaBAL, the reference consumer, shows the intended result. lucenaBAL’s template-owned files must be exactly what its answers render: when it needs something the template can’t express, add a question here rather than editing the rendered file there.

## Template conventions

- `_envops` in `copier.yml` changes the variable delimiters to `{= … =}` and comments to `{## … ##}`, so GitHub’s `${{ … }}` and shell’s `${#…}` pass through unescaped. Blocks keep `{% … %}`, with `trim_blocks` and `lstrip_blocks`, so a block tag on its own line leaves no blank line behind.
- Only files ending in `.jinja` are rendered (the suffix is dropped); others are copied as they are. Every path is rendered, and a path component that renders empty drops the file, which is how `kind` and the other answers choose files.
- `project_long_name` is only for the first line of a file’s header comment; use `project_name` everywhere else.
- Write a `help` too long for one line with `|-`, in lines of at most 76 characters, never with `>-`: Copier cuts prompts off at the terminal’s width instead of wrapping them ([questionary#398](https://github.com/tmbo/questionary/issues/398)). `Self Test` checks this.
- The `ci_*` questions hold raw lines for `cmake-matrix.yml` inputs. Render one with `| trim | indent(8)` inside a block scalar, and only when it isn’t empty.
- `default_bump` goes to both `main.yml` (`changes.yml`’s input) and `version.yml` (`bump-version.yml`’s). They must match, and so must `docs.yml`’s, or a merge is left to a version bump that never comes. The same goes for `tag-labeled`. `tag-bumps` goes only to `version.yml`: it decides what’s released, not what’s bumped.
- The settings script requires `CI Result`, which binds admins too, so every pull request must get it: only `develop.yml` reports it there, so `apply.sh` passes `--no-checks` when `develop_branches` is off.
- `develop.yml` must test everything `main.yml` does, packages included, because `ci_skip_tested_merges` skips the latter on the strength of the former: give both every new `cmake-matrix.yml` or `lint.yml` input. `Self Test` compares them, except for `configure-args`, which may differ.
- In the callers, expensive jobs depend on the `tests` output of `changes.yml`, which is off in a private repository, and cheap ones on `code`. `docs.yml` must never set `private-pages`: private docs aren’t to be published. `Self Test` checks both.
- Computed values (`version_file`, `version_header`) are `when: false` questions: never asked or recorded, recomputed on `copier update`.
- `_skip_if_exists` lists the starter files, which become the project’s own: never overwrite them on `copier update`. `_exclude` repeats the list for updates, because Copier would otherwise recreate starters a project deleted; keep the two the same. Template-owned files (workflows, `.github/dependabot.yml`, `cmake/LucenaBootstrap.cmake`, `tools/settings/apply.sh`, `tools/copier-update.sh`, `tools/check-pins.sh`, `.gitattributes`, `.shellcheckrc`, `.clang-format`) are kept current by `copier update`.
- Answers are recorded in `tools/.copier-answers.yml` (`_answers_file`). `copier update` ignores that setting when it looks for the answers and reads only `--answers-file` or the root `.copier-answers.yml`, so projects update through `tools/copier-update.sh`, which passes whichever exists; projects set up earlier may keep the root file.
- `tools/check-pins.sh` in the template is an exact copy of lucenaWorkflows’, which owns it: change it there, then copy it here. `Self Test` compares it with the one at `v3`. This repository’s own pins are in `tools/pins.conf`, whose header says how to check them.
- The rendered starters must pass their own checks: the tests (including the `find_package` install test), `format-dry` against the shipped `.clang-format` (lucenaBAL’s style; includes are regrouped and sorted case-sensitively, so the test’s include order depends on the project’s name), and a configure that leaves tracked files alone. The tracked version header (`include/<name>/<prefix>Version.hpp`, or `src/` for apps) must be byte for byte what `lucena_generate_files` writes at 0.1.0, so its template and the pre-rendered copy change together.
- Keep `{=`, `=}`, `{%`, `%}`, `{##` and `##}` out of content meant to be rendered literally. The self-test fails if any of the first four survives rendering, but doesn’t look for the comment delimiters, or in `check-pins.sh`, which isn’t rendered.
- Commit only to branches you created (`lucena-bot/<topic>`), and open a pull request when the work is ready. Never commit to `main`, merge a pull request, push a tag, or add a `version:*` label: those are the maintainer’s. Merging a pull request here releases it, as a patch unless its label says otherwise (`version:none` for no release), so say in the pull request which label it needs. Settings changes are scripts (`tools/settings/`) that the maintainer runs by hand.
- License: University of Illinois/NCSA. Keep the existing file header blocks.

## Verifying changes

Release lucenaWorkflows first when a change here uses a new module or input: `Self Test` and every project fetch it at the `workflows_ref` tag.

`Self Test` renders every kind with real Copier, once with the defaults and once with other answers (`changed`, in its Render step), then builds, tests and runs `format-dry` on the C++ ones. When you add a question, give it a value there that differs from its default. Its Render step works locally too: extract the script, replace `pipx run 'copier~=9.6'` with `copier`, set `KIND`, `ANSWERS` and `RUNNER_TEMP`, and run it in a scratch clone with the changes committed. To render by hand, use `copier copy --vcs-ref HEAD --defaults --data project_name=… --data description=… --data kind=… . <dir>` and, for the C++ kinds, configure with `-DFETCHCONTENT_SOURCE_DIR_LUCENAWORKFLOWS=<lucenaWorkflows checkout>` to test unreleased modules. Keep `--vcs-ref HEAD`: it includes uncommitted changes, while without it Copier renders the newest tag. Check `copier update` from the previous tag by hand when changing `_skip_if_exists`, a computed value, or a file’s path.

To see what a change does to a real project, try the update on scratch clones: clone this repository, copy the working tree over it, commit, and tag the next version; clone lucenaBAL and docker-claude, point `_src_path` in their answers file at that clone, commit, and run `tools/copier-update.sh --defaults`. Only template-owned files should change. An update never touches a project’s own documents, so when a change makes a starter’s wording wrong (e.g. the CI section of `AGENTS.md`), fix it by hand in each project.

`Self Test` doesn’t run `copier update`, build the docs, or build anywhere but Linux, so check those by hand when a change affects them.
