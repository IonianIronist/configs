#!/usr/bin/env bash
# Sets up everything the Neovim config in ../nvim needs:
#   system packages, a JDK, the Rust toolchain, the tree-sitter CLI, plugins (lazy.nvim),
#   language servers and tools (Mason), and tree-sitter parsers.
#
# Run as your normal user (it calls sudo where needed), inside the dev
# container or directly in Ubuntu on WSL:
#   ./scripts/setup-nvim-deps.sh
#
# Environment overrides:
#   JAVA_VERSION=26        JDK major version to install from apt
#   SKIP_APT=1             skip apt packages (already installed)
#   NVIM_CONFIG_SRC=path   config to link into ~/.config/nvim (default: the folder
#                          above scripts/ if it has init.lua, else ../nvim)
#   SYSTEM_ONLY=1          only the system part (apt, JAVA_HOME, tree-sitter CLI, rustup, sqls);
#                          the Dockerfile uses this so those live in the image
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_DIR=$(dirname "$SCRIPT_DIR")
JAVA_VERSION=${JAVA_VERSION:-26}
# The config is either the folder above scripts/ (scripts inside the config,
# as in the dotfiles repo) or a sibling nvim/ folder (this dev-env repo).
if [[ -f "$REPO_DIR/init.lua" ]]; then
  DEFAULT_CONFIG_SRC=$REPO_DIR
else
  DEFAULT_CONFIG_SRC=$REPO_DIR/nvim
fi
NVIM_CONFIG_SRC=${NVIM_CONFIG_SRC:-$DEFAULT_CONFIG_SRC}
NVIM_CONFIG_DST=${XDG_CONFIG_HOME:-$HOME/.config}/nvim

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33mWarning:\033[0m %s\n' "$*" >&2; }

if [[ $EUID -eq 0 ]]; then
  echo "Run this as your normal user, not root (it uses sudo when needed)." >&2
  exit 1
fi
if [[ -z "${SYSTEM_ONLY:-}" ]]; then
  command -v nvim >/dev/null || { echo "nvim not found. Run scripts/install-neovim.sh first." >&2; exit 1; }
fi

# --- 1. System packages ----------------------------------------------------
if [[ -z "${SKIP_APT:-}" ]]; then
  step "Installing system packages (JDK ${JAVA_VERSION}, build tools, Node, Python)"
  sudo apt-get update -qq
  # git/curl/unzip/tar: lazy.nvim + Mason; build-essential/make: telescope-fzf,
  # LuaSnip and parser builds; nodejs/npm: bash/json/yaml servers;
  # python3-venv: Mason pip packages and the jdtls launcher; ripgrep/fd: Telescope.
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    "openjdk-${JAVA_VERSION}-jdk-headless" \
    git curl wget unzip tar gzip ca-certificates build-essential make \
    nodejs npm python3 python3-venv ripgrep fd-find
  # Ubuntu calls fd "fdfind"
  if ! command -v fd >/dev/null && command -v fdfind >/dev/null; then
    sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd
  fi
fi

# JAVA_HOME for Gradle and jdtls
JAVA_HOME_DIR=$(dirname "$(dirname "$(readlink -f "$(command -v javac)")")")
for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
  [[ -f "$rc" ]] || continue
  if ! grep -q 'JAVA_HOME=' "$rc"; then
    printf '\n# Added by setup-nvim-deps.sh\nexport JAVA_HOME=%s\n' "$JAVA_HOME_DIR" >> "$rc"
  fi
done
export JAVA_HOME=$JAVA_HOME_DIR
echo "JAVA_HOME=$JAVA_HOME ($(java -version 2>&1 | head -n1))"

# --- 2. tree-sitter CLI (nvim-treesitter needs a newer one than apt ships) --
step "Installing the latest tree-sitter CLI"
case "$(uname -m)" in
  x86_64|amd64)  TS_ARCH=x64 ;;
  aarch64|arm64) TS_ARCH=arm64 ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac
TS_VERSION=$(curl -fsSLI -o /dev/null -w '%{url_effective}' \
  https://github.com/tree-sitter/tree-sitter/releases/latest | sed 's#.*/tag/##')
if command -v tree-sitter >/dev/null && [[ "v$(tree-sitter --version | awk '{print $2}')" == "$TS_VERSION" ]]; then
  echo "tree-sitter ${TS_VERSION} already installed."
else
  TMP=$(mktemp -d)
  curl -fsSL -o "$TMP/ts.gz" \
    "https://github.com/tree-sitter/tree-sitter/releases/download/${TS_VERSION}/tree-sitter-linux-${TS_ARCH}.gz"
  gunzip "$TMP/ts.gz"
  sudo install -m 0755 "$TMP/ts" /usr/local/bin/tree-sitter
  rm -rf "$TMP"
  echo "Installed $(tree-sitter --version)"
fi

# --- 2b. Rust toolchain (rustup), for rust-analyzer / rustaceanvim ----------
step "Installing the Rust toolchain (rustup, stable, with rust-analyzer)"
export PATH="$HOME/.cargo/bin:$PATH"
if ! command -v rustup >/dev/null; then
  curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs \
    | sh -s -- -y --no-modify-path --profile minimal --default-toolchain stable
fi
rustup update stable --no-self-update >/dev/null
rustup component add rust-analyzer rust-src rustfmt clippy
for rc in "$HOME/.zshrc" "$HOME/.bashrc"; do
  [[ -f "$rc" ]] || continue
  grep -q '.cargo/bin' "$rc" || printf '\n# Added by setup-nvim-deps.sh\nexport PATH="$HOME/.cargo/bin:$PATH"\n' >> "$rc"
done
echo "$(rustc --version), $(rust-analyzer --version)"

# --- 2c. sqls (SQL language server) ----------------------------------------
# Mason only offers sqls as a Go source build (and its npm alternative, sqlls,
# no longer starts on current Node), so install the release binary.
step "Installing the latest sqls (SQL language server)"
SQLS_VERSION=$(curl -fsSLI -o /dev/null -w '%{url_effective}' \
  https://github.com/sqls-server/sqls/releases/latest | sed 's#.*/tag/##')
if command -v sqls >/dev/null && [[ "$(sqls --version 2>/dev/null)" == *"${SQLS_VERSION#v}"* ]]; then
  echo "sqls ${SQLS_VERSION} already installed."
elif [[ "$(uname -m)" != "x86_64" ]]; then
  warn "sqls only publishes x86_64 Linux builds; skipping SQL support on $(uname -m)."
else
  TMP=$(mktemp -d)
  curl -fsSL -o "$TMP/sqls.zip" \
    "https://github.com/sqls-server/sqls/releases/download/${SQLS_VERSION}/sqls-linux-${SQLS_VERSION#v}.zip"
  unzip -q "$TMP/sqls.zip" -d "$TMP"
  sudo install -m 0755 "$(find "$TMP" -type f -name sqls | head -n1)" /usr/local/bin/sqls
  rm -rf "$TMP"
  echo "Installed sqls ${SQLS_VERSION}"
fi

if [[ -n "${SYSTEM_ONLY:-}" ]]; then
  echo
  echo "System part done (SYSTEM_ONLY)."
  exit 0
fi

# --- 3. Neovim config -------------------------------------------------------
step "Linking the Neovim config"
if [[ "$(readlink -f "$NVIM_CONFIG_DST" 2>/dev/null)" == "$(readlink -f "$NVIM_CONFIG_SRC")" ]] \
   || [[ -f "$NVIM_CONFIG_DST/init.lua" && "$(cat "$NVIM_CONFIG_DST/init.lua")" == "$(cat "$NVIM_CONFIG_SRC/init.lua")" ]]; then
  echo "$NVIM_CONFIG_DST already uses this config."
elif [[ -e "$NVIM_CONFIG_DST" ]] && [[ -n "$(ls -A "$NVIM_CONFIG_DST" 2>/dev/null)" ]]; then
  BACKUP="$NVIM_CONFIG_DST.bak.$(date +%Y%m%d%H%M%S)"
  warn "$NVIM_CONFIG_DST already has a different config; moving it to $BACKUP"
  mv "$NVIM_CONFIG_DST" "$BACKUP"
  ln -s "$NVIM_CONFIG_SRC" "$NVIM_CONFIG_DST"
else
  mkdir -p "$(dirname "$NVIM_CONFIG_DST")"
  rmdir "$NVIM_CONFIG_DST" 2>/dev/null || true
  ln -s "$NVIM_CONFIG_SRC" "$NVIM_CONFIG_DST"
  echo "Linked $NVIM_CONFIG_DST -> $NVIM_CONFIG_SRC"
fi

# --- 4. Plugins ---------------------------------------------------------------
step "Installing plugins (lazy.nvim)"
nvim --headless "+Lazy! restore" +qa 2>&1 | tail -n 5 || true
nvim --headless "+Lazy! sync" +qa 2>&1 | tail -n 5

# --- 5. Language servers and tools -------------------------------------------
step "Installing language servers and tools (Mason)"
# Don't stop on a failed package here; the check at the end reports it.
nvim --headless "+MasonToolsInstallSync" +qa 2>&1 | grep -vE '^\s*$' | grep -v nvim-treesitter | tail -n 20 || true

# Fallback for jdtls: Mason's registry entry sometimes points at an Eclipse
# snapshot that has already been deleted. Then install the latest jdtls
# milestone release directly, into the place ftplugin/java.lua also checks.
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/nvim"
if [[ ! -x "$DATA_DIR/mason/bin/jdtls" ]]; then
  warn "Mason could not install jdtls; installing the latest milestone from download.eclipse.org instead"
  BASE=https://download.eclipse.org/jdtls/milestones
  JDTLS_VERSION=$(curl -fsSL "$BASE/" | grep -oE "milestones/[0-9]+\.[0-9]+\.[0-9]+'" | sed "s#milestones/##; s#'##" | sort -V | tail -n1)
  JDTLS_FILE=$(curl -fsSL "$BASE/$JDTLS_VERSION/" | grep -oE "jdt-language-server-${JDTLS_VERSION}-[0-9]+\.tar\.gz" | head -n1)
  if [[ "$(cat "$DATA_DIR/jdtls/.version" 2>/dev/null)" == "$JDTLS_FILE" ]]; then
    echo "jdtls ${JDTLS_VERSION} already installed in $DATA_DIR/jdtls"
  else
    TMP=$(mktemp -d)
    curl -fsSL -o "$TMP/$JDTLS_FILE" "$BASE/$JDTLS_VERSION/$JDTLS_FILE"
    EXPECTED=$(curl -fsSL "$BASE/$JDTLS_VERSION/$JDTLS_FILE.sha256" | awk '{print $1}')
    echo "$EXPECTED  $TMP/$JDTLS_FILE" | sha256sum -c --quiet -
    rm -rf "$DATA_DIR/jdtls"
    mkdir -p "$DATA_DIR/jdtls"
    tar -xzf "$TMP/$JDTLS_FILE" -C "$DATA_DIR/jdtls"
    rm -rf "$TMP"
    echo "$JDTLS_FILE" > "$DATA_DIR/jdtls/.version"
    echo "Installed jdtls ${JDTLS_VERSION} to $DATA_DIR/jdtls"
  fi
fi

# --- 6. Tree-sitter parsers ----------------------------------------------------
step "Installing tree-sitter parsers"
nvim --headless \
  -c "lua require('nvim-treesitter').install(require('config.parsers')):wait(900000)" \
  -c qa 2>&1 | tail -n 5

# --- 7. Check ----------------------------------------------------------------
step "Checking"
MASON_BIN="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/mason/bin"
missing=0
if [[ -x "$MASON_BIN/jdtls" || -x "$DATA_DIR/jdtls/bin/jdtls" ]]; then echo "  ok      jdtls"; else echo "  MISSING jdtls"; missing=1; fi
for bin in intellij-server lua-language-server bash-language-server \
           vscode-json-language-server yaml-language-server lemminx stylua shfmt \
           pyright typescript-language-server tailwindcss-language-server \
           ktlint detekt ruff prettierd shellcheck hadolint; do
  if [[ -x "$MASON_BIN/$bin" ]]; then echo "  ok      $bin"; else echo "  MISSING $bin"; missing=1; fi
done
if [[ -d "${XDG_DATA_HOME:-$HOME/.local/share}/nvim/mason/packages/vscode-spring-boot-tools" ]]; then
  echo "  ok      spring-boot-tools"
else
  echo "  MISSING spring-boot-tools"; missing=1
fi
for bin in java tree-sitter rg fd node rust-analyzer cargo rustfmt sqls; do
  if command -v "$bin" >/dev/null; then echo "  ok      $bin"; else echo "  MISSING $bin"; missing=1; fi
done
if [[ $missing -ne 0 ]]; then
  warn "Some tools are missing. Re-run this script, or open nvim and run :Mason to see errors."
  exit 1
fi
echo
echo "Done. Open a new shell (for JAVA_HOME), then run: nvim"
