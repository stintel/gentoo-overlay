#!/bin/bash
set -euo pipefail

# The first parent of the pull request merge commit is the base.
git diff --no-renames --name-only -z HEAD^1 HEAD |
	while IFS= read -r -d '' path; do
		[[ $path =~ ^([a-z0-9+_-]+/[a-zA-Z0-9+_.-]+)/ ]] || continue
		package=${BASH_REMATCH[1]}
		if compgen -G "$package/*.ebuild" > /dev/null; then
			echo "$package"
		fi
	done | sort -u
