#!/usr/bin/env bash
# Build a .deb from the current checkout and install it over the release package.
# Version = <Cargo version>+novian.<git sha>: sorts above the same upstream release,
# below the next one, so `dpkg -l` shows which build is installed.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

if [[ "${1:-}" == "sync" ]]; then
  git fetch upstream
  git merge --no-edit upstream/main  # stops here on conflict; fix, commit, rerun without "sync"
fi

base="$(awk -F'"' '/^version *=/{print $2; exit}' Cargo.toml)"
sha="$(git rev-parse --short HEAD)"
dirty=""; git diff --quiet HEAD || dirty=".dirty"
export ZALUX_PKG_VERSION="${base}+novian.${sha}${dirty}"

rm -f dist/zalux-r_*.deb
scripts/package-linux.sh deb
deb="dist/zalux-r_${ZALUX_PKG_VERSION}_amd64.deb"
echo "[novian] installing $deb"
sudo apt install -y --allow-downgrades "./$deb"
dpkg -l zalux-r | tail -1
