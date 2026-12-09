# install-neovim.sh

Installs the latest stable Neovim release (or a pinned version) from GitHub.

## What it does

1. Detects the CPU architecture (`x86_64` or `arm64`).
2. Asks the GitHub API for the latest release (or the tag you pinned). If the
   API is unavailable, for example because of its rate limit, it follows the
   `releases/latest` redirect instead.
3. Stops early if that exact version is already installed.
4. Downloads `nvim-linux-<arch>.tar.gz` and checks it against the SHA-256
   digest GitHub publishes for the asset. A mismatch aborts the install. If no
   digest is available (API down), it warns and continues.
5. Replaces `/opt/nvim` with the new release and links
   `/usr/local/bin/nvim` to it.

## Usage

```bash
sudo ./nvim/scripts/install-neovim.sh                        # latest stable
sudo NVIM_VERSION=v0.12.6 ./nvim/scripts/install-neovim.sh   # a specific version
```

In the dev container the script is also installed as `install-neovim`, so
`sudo install-neovim` works from any folder. The Dockerfile runs it during
the image build.

| Variable | Default | Meaning |
| --- | --- | --- |
| `NVIM_VERSION` | latest stable | Release tag to install, e.g. `v0.12.6` |

## Requirements

`bash`, `curl`, `tar`, `sha256sum` and root (sudo). All of these are present
on a stock Ubuntu WSL install.

## Where things go

| Path | Content |
| --- | --- |
| `/opt/nvim` | The extracted release (replaced on every install) |
| `/usr/local/bin/nvim` | Symlink to `/opt/nvim/bin/nvim` |

## Upgrading and removing

- Upgrade: run the script again. It does nothing if you're already on the
  latest version.
- Downgrade: run it with `NVIM_VERSION`.
- Remove: `sudo rm -rf /opt/nvim /usr/local/bin/nvim`.

If Ubuntu's own `neovim` apt package is also installed, `/usr/local/bin`
comes first on the default PATH, so this version wins. Check with
`which nvim` and `nvim --version`.
