#!/usr/bin/env bash
#
# Lucena Repository Template
# “tools/settings/self.sh”
# Copyright © 2026 Lucena
# All Rights Reserved
#
# This file is distributed under the University of Illinois Open Source
# License. See LICENSE.md for details.
#
# Applies lucenaRepoT’s own GitHub settings with lucenaWorkflows’
# `tools/settings/apply-settings.sh`; run it by hand from this repository
# once it’s on GitHub, with `--dry-run` first. Extra options are passed on.
#
#   - The standard rulesets (see lucenaWorkflows’ `apply-settings.sh`), with
#     `Template Result` as `main`’s check: it changes only when an admin merges
#     a pull request whose commits are signed and whose check passed.
#   - The `version:*` labels. Merging a pull request tags it once `Self Test`
#     passes, as a patch unless its label says otherwise (`version:none` for no
#     tag), and Copier offers the newest tag to `copier update`. It needs the
#     release App on this repository, with Contents read and write, and its
#     credentials in the `release` environment (`--env-secret
#     RELEASE_APP_CLIENT_ID=<client-id>` and `--env-secret
#     RELEASE_APP_PRIVATE_KEY=@<app>.private-key.pem`).
#   - Only that App and admins can create, move or delete `v*` tags. The App
#     pushes only tags, so it doesn’t bypass `main`’s rulesets
#     (`--app-tags-only`). It’s named
#     below by its App ID, from its settings page.
#
# The script is downloaded at lucenaWorkflows v3 (override with
# LUCENA_WORKFLOWS_REF), or taken from a local checkout in
# LUCENA_WORKFLOWS_DIR.

set -euo pipefail

if [ -n "${LUCENA_WORKFLOWS_DIR:-}" ]; then
	script="${LUCENA_WORKFLOWS_DIR}/tools/settings/apply-settings.sh"
else
	script="$(mktemp)"
	trap 'rm -f "${script}"' EXIT
	gh api -H "Accept: application/vnd.github.raw+json" \
		"repos/bitweeder/lucenaWorkflows/contents/tools/settings/apply-settings.sh?ref=${LUCENA_WORKFLOWS_REF:-v3}" \
		> "${script}"
fi

bash "${script}" \
	--app-id 6029695 \
	--app-tags-only \
	--check "Template Result" \
	"$@"
