# AGENTS.md

This file provides guidance to coding agents when working with code in this repository.

## What this is

A Copier template (`copier.yml`, with the files to render in `template/`) for Lucena projects; `README.md` explains its use and every question. It writes the per-repository callers of [lucenaWorkflows](https://github.com/bitweeder/lucenaWorkflows), which holds the reusable workflows, actions and CMake modules; behaviour belongs there, and this template only wires it up. A change to a lucenaWorkflows input or module usually needs a matching change here, and lucenaBAL, the reference consumer, shows the intended result.

## Template conventions

- `_envops` in `copier.yml` changes the variable delimiters to `{= … =}` and comments to `{## … ##}`, so GitHub’s `${{ … }}` and shell’s `${#…}` pass through unescaped. Blocks keep `{% … %}`, with `trim_blocks` and `lstrip_blocks`, so a block tag on its own line leaves no blank line behind.
- Only files ending in `.jinja` are rendered (the suffix is dropped); others are copied as they are. Every path is rendered, and a path component that renders empty drops the file, which is how `kind` and the other answers choose files.
- Computed values (`version_file`, `version_header`, `msvc_latest`) are `when: false` questions: never asked or recorded, recomputed on `copier update`.
- `_skip_if_exists` lists the starter files, which become the project’s own: never overwrite them on `copier update`. Template-owned files (workflows, `cmake/LucenaBootstrap.cmake`, `tools/settings/apply.sh`, `tools/copier-update.sh`, `.gitattributes`, `.clang-format`) are kept current by `copier update`.
- Answers are recorded in `tools/.copier-answers.yml` (`_answers_file`). `copier update` ignores that setting when it looks for the answers and reads only `--answers-file` or the root `.copier-answers.yml`, so projects update through `tools/copier-update.sh`, which passes whichever exists; projects set up earlier may keep the root file.
- The rendered starters must pass their own checks: the tests (including the `find_package` install test), `format-dry` against the shipped `.clang-format` (lucenaBAL’s style; includes are regrouped and sorted case-sensitively, so the test’s include order depends on the project’s name), and a configure that leaves tracked files alone. The tracked version header (`include/<name>/<prefix>Version.hpp`, or `src/` for apps) must be byte for byte what `lucena_generate_files` writes at 0.1.0, so its template and the pre-rendered copy change together.
- Keep `{=`, `=}`, `{##` and `##}` out of content meant to be rendered literally; the self-test fails if any delimiter survives rendering.
- Never make a git commit on your own: leave every change uncommitted for the maintainer to review. Settings changes are scripts (`tools/settings/`) that the maintainer runs by hand.
- License: University of Illinois/NCSA. Keep the existing file header blocks.

## Verifying changes

`Self Test` renders every kind with real Copier and builds the C++ ones; locally, render with `copier copy --vcs-ref HEAD --defaults --data project_name=… --data description=… --data kind=… . <dir>` and, for the C++ kinds, configure with `-DFETCHCONTENT_SOURCE_DIR_LUCENAWORKFLOWS=<lucenaWorkflows checkout>` to test unreleased modules. Check `copier update` from the previous tag by hand when changing `_skip_if_exists`, a computed value, or a file’s path.
