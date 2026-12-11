#!/usr/bin/env bash
# One-time setup for the explain-video skill: install the pinned video-explainer-kit
# release bundle (self-contained: kit, tiny-video-renderer in render/, unbranded fonts),
# this skill's MetaMask theme into it, the theme's Tailwind sheet, and the speech stack
# (Kokoro TTS + Whisper). Idempotent: safe to re-run. Override the cache location with
# XDG_CACHE_HOME. The kit version and its sha256 are pinned HERE, in one place, and
# nowhere else.
set -euo pipefail

VERSION=0.2.0
SHA256=0afd4be45be0b2c6ae17f51b2b231e094c49bc3f317cf342c8f851a26f68446b

CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/video-explainer-kit"
KIT="$CACHE/video-explainer-kit-$VERSION"
SKILL="$(cd "$(dirname "$0")/.." && pwd)"
THEME="$KIT/themes/metamask"

download() { # download <url> <sha256> <dest>
	if [[ ! -f "$3" ]] || ! (shasum -a 256 -c <<<"$2  $3" >/dev/null 2>&1); then
		curl -fsSL "$1" -o "$3"
		(shasum -a 256 -c <<<"$2  $3" >/dev/null 2>&1) || { echo "setup.sh: bad sha256 for $3" >&2; exit 1; }
	fi
}

# 1. The kit release bundle: the kit, the tiny-video-renderer pinned by the kit's tvr.pin
#    (already extracted into render/), and the unbranded fonts the theme's @font-face uses
if [[ ! -x "$KIT/bin/explainer" ]]; then
	TARBALL="$CACHE/video-explainer-kit-$VERSION.tar.gz"
	mkdir -p "$CACHE"
	download "https://github.com/Prithpal-Sooriya/video-explainer-kit/releases/download/v$VERSION/video-explainer-kit-$VERSION.tar.gz" "$SHA256" "$TARBALL"
	tar -xzf "$TARBALL" -C "$CACHE"
fi

# 2. This skill's MetaMask theme, installed into the kit (browser and Node both resolve it
#    through the project's `kit` symlink; see SKILL.md)
[[ "$THEME" == */video-explainer-kit*/themes/metamask ]] || { echo "setup.sh: refusing unsafe path $THEME" >&2; exit 1; }
rm -rf "$THEME"
cp -R "$SKILL/assets/themes/metamask" "$THEME"

# 3. The theme's Tailwind sheet from tokens.json, then the speech stack (venv + models)
"$KIT/bin/explainer" tokens build --theme "$THEME"
"$KIT/bin/explainer" setup

echo "setup.sh: kit $VERSION ready at $KIT (export EXPLAINER_KIT=$KIT if you moved the cache)"
