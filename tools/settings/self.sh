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
# Applies lucenaRepoT's own GitHub settings with lucenaWorkflows'
# `tools/settings/apply-settings.sh`; run it by hand from this repository
# once it's on GitHub, with `--dry-run` first. Extra options are passed on.
#
#   - The standard rulesets (see lucenaWorkflows' `apply-settings.sh`), with
#     `Template Result` as `main`'s check: signed commits and pull requests,
#     which an admin can bypass, and no force pushes or deletions at all. No
#     version labels: releases are tagged by hand (`git tag -a vX.Y.Z`), and
#     Copier offers the newest tag to `copier update`.
#   - `v*` tags can't be moved or deleted, except by administrators; anyone
#     with write access can create one.
#
# The script is downloaded at lucenaWorkflows v2 (override with
# LUCENA_WORKFLOWS_REF), or taken from a local checkout in
# LUCENA_WORKFLOWS_DIR.

set -euo pipefail

if [ -n "${LUCENA_WORKFLOWS_DIR:-}" ]; then
	script="${LUCENA_WORKFLOWS_DIR}/tools/settings/apply-settings.sh"
else
	script="$(mktemp)"
	trap 'rm -f "${script}"' EXIT
	gh api -H "Accept: application/vnd.github.raw+json" \
		"repos/bitweeder/lucenaWorkflows/contents/tools/settings/apply-settings.sh?ref=${LUCENA_WORKFLOWS_REF:-v2}" \
		> "${script}"
fi

bash "${script}" \
	--no-labels \
	--no-app \
	--check "Template Result" \
	--no-tag-creation \
	"$@"
