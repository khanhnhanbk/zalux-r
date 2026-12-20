#!/usr/bin/env bash
# Novian's fork build/install helper.
#   (no arg)  build .deb locally and install it (slow, uses this machine)
#   sync      merge upstream/main into novian and push; GitHub Actions builds the .deb
#   get       download the latest GitHub-built .deb (novian-latest release) and install it
# Version = <Cargo version>+novian.<git sha>: sorts above the same upstream release,
# below the next one, so `dpkg -l` shows which build is installed.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
repo="khanhnhanbk/zalux-r"

case "${1:-}" in
  sync)
    git fetch upstream
    git merge --no-edit upstream/main  # stops here on conflict; fix, commit, rerun
    git push origin novian
    echo "[novian] pushed; CI build: https://github.com/$repo/actions"
    exit 0 ;;
  get)
    tmp="$(mktemp -d)"
    gh release download novian-latest -R "$repo" -p '*.deb' -D "$tmp"
    sudo apt install -y --allow-downgrades "$tmp"/*.deb
    rm -rf "$tmp"
    dpkg -l zalux-r | tail -1
    exit 0 ;;
esac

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
