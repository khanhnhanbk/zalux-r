# zalux-r (Novian's fork)

Unofficial Zalo desktop client (Rust/GPUI). Upstream: github.com/todo-laterx/zalux-r.

## Branches / remotes
- `upstream` = todo-laterx/zalux-r. `main` tracks `upstream/main`, never edit it.
- `origin` = github.com/khanhnhanbk/zalux-r (public fork, GPLv3). Push only `novian` there, never `main` or `v*` tags (those trigger upstream's release/pages workflows).
- `novian` = Novian's changes on top. All edits go here.

## Run / build / install
- Dev run: `cargo run --release --bin zalux-r`
- Default flow (no local build): `scripts/novian-install.sh sync` (rebase onto upstream, force-push) then, when CI is green, `scripts/novian-install.sh get` (download + install).
- CI: `.github/workflows/novian-deb.yml`, every push to `novian` replaces the `novian-latest` prerelease. Watch: `gh run watch -R khanhnhanbk/zalux-r`.
- Local build + install (slow, blocks the machine): `scripts/novian-install.sh`
- Check: `cargo check --bin zalux-r`; installed version: `dpkg -l zalux-r` (expect `X.Y.Z+novian.<sha>`)

## Build deps (Ubuntu)
`sudo apt install libvulkan-dev libwayland-dev libxkbcommon-dev libxkbcommon-x11-dev libxcb1-dev libfontconfig1-dev libasound2-dev libopus-dev libdbus-1-dev libssl-dev cmake pkg-config dpkg-dev`

## Settled decisions
- Install via .deb (not AppImage): updater treats /usr/bin install as `SystemPackage` and never overwrites it, only notifies. That notice = signal to run `sync`.
- Own builds have no `ZALUX_UPDATER_PUBKEY`; fine since updater never self-installs for .deb.
- `scripts/package-linux.sh` patched to honor `ZALUX_PKG_VERSION` (only upstream file touched; keep diffs to upstream files small to avoid merge conflicts).
- App data: `~/.local/share/me.zalo.lite.unofficial/` (keyring service `me.zalo.lite.unofficial`). Reinstalling the package keeps it.
- Window close on GNOME Wayland: use upstream's CSD titlebar (`render_csd_titlebar` in src/ui/mod.rs, since v1.1.0). Own chat-header X was dropped (277693e) as a duplicate.
- After each `sync`: check whether upstream now does something our branch also does; prefer upstream's and drop ours.
- Vietnamese typing (ibus-bamboo, Wayland): use bamboo's pre-edit mode for zalux. Direct mode breaks because gpui-pre-linux ignores `zwp_text_input_v3::Event::DeleteSurroundingText` (wayland/client.rs), so old chars are never deleted. Patching the vendored crate was rejected (re-port on every gpui bump).
- Sync = rebase (Novian's choice, 2026-12-20), not merge: `novian` stays a short linear stack on upstream/main; force-push to origin is expected.
- Drafts do not jump to the top of the sidebar: the `promote_draft_entries` call in src/ui/sidebar.rs is removed ("Chưa gửi:" label kept).
- Tray reopen busy cursor on GNOME: we consume the appindicator's XDG activation token ourselves (src/system/xdg_activation.rs) because gpui has no external-token API.
