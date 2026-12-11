#!/bin/bash
set -euo pipefail

echo '*/*::stintel ~amd64' > /etc/portage/package.accept_keywords/stintel

targets=()
for package in "$@"; do
	if portageq best_visible / "$package::stintel"; then
		targets+=("$package::stintel")
	else
		echo "Skipping $package (no visible amd64 version)"
	fi
done

# Use binary dependencies, but build the changed packages from source.
if (( ${#targets[@]} )); then
	emerge --getbinpkg --oneshot --keep-going --usepkg-exclude="$*" "${targets[@]}"
fi
