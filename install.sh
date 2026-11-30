#!/bin/sh
# Installs the droidkit standalone binary on Linux and macOS.
#
#   curl -fsSL https://raw.githubusercontent.com/sawongam/droidkit/master/install.sh | sh
#
# Options (environment variables):
#   DROIDKIT_VERSION      version to install, e.g. 1.0.1 (default: latest)
#   DROIDKIT_INSTALL_DIR  where to put the binary (default: ~/.local/bin)
set -eu

repo="sawongam/droidkit"
version="${DROIDKIT_VERSION:-latest}"
install_dir="${DROIDKIT_INSTALL_DIR:-$HOME/.local/bin}"

say() { printf '%s\n' "$*"; }
die() { printf 'droidkit install: %s\n' "$*" >&2; exit 1; }

case "$(uname -s)" in
  Linux) os=linux ;;
  Darwin) os=macos ;;
  *) die "unsupported OS $(uname -s); on Windows use install.ps1" ;;
esac

case "$(uname -m)" in
  x86_64 | amd64) arch=x64 ;;
  aarch64 | arm64) arch=arm64 ;;
  *) die "unsupported CPU $(uname -m)" ;;
esac

# A shell running under Rosetta reports x86_64 on Apple Silicon.
if [ "$os" = macos ] && [ "$arch" = x64 ] &&
  [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = 1 ]; then
  arch=arm64
fi

target="droidkit-$os-$arch"
if [ "$version" = latest ]; then
  base="https://github.com/$repo/releases/latest/download"
else
  base="https://github.com/$repo/releases/download/v${version#v}"
fi

if command -v curl >/dev/null 2>&1; then
  fetch() { curl -fsSL "$1" -o "$2"; }
elif command -v wget >/dev/null 2>&1; then
  fetch() { wget -qO "$2" "$1"; }
else
  die "curl or wget is required"
fi

if command -v sha256sum >/dev/null 2>&1; then
  sha256() { sha256sum "$1" | cut -d' ' -f1; }
else
  sha256() { shasum -a 256 "$1" | cut -d' ' -f1; }
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

say "Downloading $target ($version)…"
fetch "$base/$target.tar.gz" "$tmp/$target.tar.gz" ||
  die "download failed: $base/$target.tar.gz"
fetch "$base/SHA256SUMS" "$tmp/SHA256SUMS" || die "could not download SHA256SUMS"

expected="$(grep " $target.tar.gz\$" "$tmp/SHA256SUMS" | cut -d' ' -f1)"
[ -n "$expected" ] || die "no checksum for $target.tar.gz"
[ "$(sha256 "$tmp/$target.tar.gz")" = "$expected" ] || die "checksum mismatch"

tar -xzf "$tmp/$target.tar.gz" -C "$tmp"
mkdir -p "$install_dir"
mv -f "$tmp/droidkit" "$install_dir/droidkit"
chmod 755 "$install_dir/droidkit"

say "Installed $("$install_dir/droidkit" --version 2>/dev/null || echo droidkit) to $install_dir/droidkit"
case ":$PATH:" in
  *":$install_dir:"*) say "Run: droidkit setup" ;;
  *)
    say ""
    say "$install_dir is not on your PATH. Add this to your shell profile:"
    say "  export PATH=\"$install_dir:\$PATH\""
    ;;
esac
