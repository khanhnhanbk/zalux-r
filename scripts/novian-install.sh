#!/usr/bin/env bash
# Novian's fork build/install helper.
#   (no arg)  build .deb locally and install it (slow, uses this machine)
#   sync      rebase novian onto upstream/main and force-push; GitHub Actions builds the .deb
#   get       download the latest GitHub-built .deb (novian-latest release) and install it
# Version = <Cargo version>+novian.<git sha>: sorts above the same upstream release,
# below the next one, so `dpkg -l` shows which build is installed.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
repo="khanhnhanbk/zalux-r"

case "${1:-}" in
  sync)
    git checkout novian
    git fetch upstream
    git rebase upstream/main  # stops on conflict: fix, git rebase --continue, then git push --force-with-lease origin novian
    git push --force-with-lease origin novian
    echo "[novian] pushed; CI build: https://github.com/$repo/actions"
    exit 0 ;;
  get)
    tmp="$(mktemp -d)"; chmod 755 "$tmp"  # let apt's _apt user read the .deb
    trap 'rm -rf "$tmp"' EXIT  # never leave the .deb behind, even on failure
    gh release download novian-latest -R "$repo" -p '*.deb' -D "$tmp"
    sudo apt install -y --allow-downgrades "$tmp"/*.deb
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
rm -f "$deb"
dpkg -l zalux-r | tail -1
