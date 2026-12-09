#!/usr/bin/env bash
# Installs the latest stable Neovim release from GitHub into /opt/nvim
# and links it to /usr/local/bin/nvim.
#
# Usage: sudo ./install-neovim.sh            # latest stable
#        sudo NVIM_VERSION=v0.12.7 ./install-neovim.sh   # pin a version
#
# Works the same inside the dev container and directly in Ubuntu on WSL.
set -euo pipefail

INSTALL_DIR=/opt/nvim
BIN_LINK=/usr/local/bin/nvim

case "$(uname -m)" in
  x86_64|amd64)  ARCH=x86_64 ;;
  aarch64|arm64) ARCH=arm64 ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

API=https://api.github.com/repos/neovim/neovim/releases
if [[ -n "${NVIM_VERSION:-}" ]]; then
  RELEASE_JSON=$(curl -fsSL "$API/tags/${NVIM_VERSION}" 2>/dev/null || true)
else
  RELEASE_JSON=$(curl -fsSL "$API/latest" 2>/dev/null || true)
  NVIM_VERSION=$(printf '%s' "$RELEASE_JSON" \
    | sed -n 's/^  "tag_name": "\(v[^"]*\)".*/\1/p' | head -n1)
  if [[ -z "$NVIM_VERSION" ]]; then
    # API unavailable (e.g. rate limited): follow the /releases/latest redirect.
    NVIM_VERSION=$(curl -fsSLI -o /dev/null -w '%{url_effective}' \
      https://github.com/neovim/neovim/releases/latest | sed 's#.*/tag/##')
  fi
fi
if [[ ! "$NVIM_VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Could not determine Neovim version (got '$NVIM_VERSION')" >&2
  exit 1
fi

if command -v nvim >/dev/null 2>&1 && \
   nvim --version | head -n1 | grep -qx "NVIM ${NVIM_VERSION}"; then
  echo "Neovim ${NVIM_VERSION} is already installed."
  exit 0
fi

ASSET="nvim-linux-${ARCH}.tar.gz"
URL="https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/${ASSET}"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

echo "Downloading Neovim ${NVIM_VERSION} (${ARCH})..."
curl -fsSL -o "$TMP/$ASSET" "$URL"

# Verify against the sha256 digest GitHub publishes for the release asset.
EXPECTED_SHA=$(printf '%s' "$RELEASE_JSON" | awk -v a="\"name\": \"${ASSET}\"" '
  index($0, a) { found=1 }
  found && /"digest": "sha256:/ { sub(/.*sha256:/, ""); sub(/".*/, ""); print; exit }')
if [[ -n "$EXPECTED_SHA" ]]; then
  echo "${EXPECTED_SHA}  $TMP/$ASSET" | sha256sum -c --quiet -
  echo "Checksum OK."
else
  echo "Warning: no checksum available from the GitHub API, skipping verification." >&2
fi

rm -rf "$INSTALL_DIR"
mkdir -p "$INSTALL_DIR"
tar -xzf "$TMP/$ASSET" -C "$INSTALL_DIR" --strip-components=1
ln -sf "$INSTALL_DIR/bin/nvim" "$BIN_LINK"

echo "Installed: $(nvim --version | head -n1)"
