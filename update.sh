#!/usr/bin/env bash
# Run passthru.updateScript for packages that define one.
# Usage:
#   ./update.sh              # update all packages with updateScript
#   ./update.sh claude       # update specific package(s)
#   ./update.sh --list       # list updatable packages, don't run
set -euo pipefail

FLAKE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYSTEM=$(nix eval --impure --raw --expr 'builtins.currentSystem')

# Copy flake source (and inputs) into the nix store. Evaluation can reference
# store paths of the source without realising them, which makes updateScripts
# fail. Source changes after each update, so call before every eval/update.
ensure_source_in_store() {
  nix flake archive --no-write-lock-file "${FLAKE_ROOT}" >/dev/null
}

discover_updatable() {
  ensure_source_in_store
  nix eval --raw "${FLAKE_ROOT}#packages.${SYSTEM}" \
    --apply 'pkgs:
      let names = builtins.attrNames pkgs;
      in builtins.concatStringsSep "\n" (
        builtins.filter (n: pkgs.${n} ? passthru && pkgs.${n}.passthru ? updateScript) names
      )' 2>/dev/null
}

if [[ $# -eq 0 ]]; then
  mapfile -t packages < <(discover_updatable)
elif [[ "$1" == "--list" ]]; then
  discover_updatable
  exit 0
else
  packages=("$@")
fi

if [[ ${#packages[@]} -eq 0 ]]; then
  echo "No packages with updateScript found" >&2
  exit 1
fi

echo "Updating: ${packages[*]}"
for pkg in "${packages[@]}"; do
  echo "==> $pkg"
  ensure_source_in_store
  nix-update --flake --use-update-script "$pkg"
done
