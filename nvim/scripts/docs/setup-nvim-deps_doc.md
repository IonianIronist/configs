# setup-nvim-deps.sh

Sets up everything the Neovim config in `nvim/` needs: system packages, a JDK,
the Rust toolchain, the tree-sitter CLI, the plugins, the language servers and the tree-sitter
parsers. Run it once after the container (or WSL distro) is created, and again
whenever you want to update things. Running it twice is safe.

## Usage

Run it as your normal user, not with sudo. The script calls sudo itself where
it needs to.

```bash
./nvim/scripts/setup-nvim-deps.sh
```

Run it from the root of the configs repo. A first run takes a few minutes, and
most of that is downloading the language servers. Open a new shell afterwards
so `JAVA_HOME` is set.

| Variable | Default | Meaning |
| --- | --- | --- |
| `JAVA_VERSION` | `26` | JDK major version installed from apt (`openjdk-<N>-jdk-headless`). 26 matches the demo project's Gradle toolchain. |
| `SKIP_APT` | unset | Set to `1` to skip the apt step, e.g. on a re-run. |
| `NVIM_CONFIG_SRC` | the folder above `scripts/` (this `nvim/` folder) | Config to link into `~/.config/nvim`. |
| `SYSTEM_ONLY` | unset | Set to `1` to run only steps 1 to 5 (apt, JAVA_HOME, tree-sitter CLI, Rust, sqls). The Dockerfile does this, so those are part of the image and survive a container rebuild. |

Neovim itself must already be installed (see `install-neovim_doc.md`).

## Steps

1. **System packages** (apt): the JDK; `git`, `curl`, `unzip`, `tar`
   (lazy.nvim and Mason); `build-essential`, `make` (telescope-fzf-native,
   LuaSnip and parser builds); `nodejs`, `npm` (bash, JSON, YAML, Python, TypeScript and Tailwind servers);
   `python3`, `python3-venv` (Mason pip packages, the jdtls launcher, Python);
   `ripgrep`, `fd-find` (Telescope). It also links `fd` to Ubuntu's `fdfind`.
2. **JAVA_HOME**: added to `~/.zshrc` and `~/.bashrc` if they don't set it yet.
3. **tree-sitter CLI**: the latest release from GitHub, put in
   `/usr/local/bin/tree-sitter`. nvim-treesitter needs 0.26.1 or later, and
   Ubuntu's apt package is older than that.
4. **Rust toolchain**: rustup with the stable toolchain and the
   `rust-analyzer`, `rust-src`, `rustfmt` and `clippy` components, in
   `~/.cargo` and `~/.rustup`. `~/.cargo/bin` is added to the PATH in
   `~/.zshrc` and `~/.bashrc`. rustaceanvim uses this rust-analyzer, not
   Mason's.
5. **sqls**: the latest SQL language server release binary, put in
   `/usr/local/bin/sqls`. Mason can only build sqls from Go source, and its npm
   alternative (sqlls) crashes on current Node. sqls publishes x86_64 builds
   only, so on an ARM machine this step is skipped with a warning.
6. **Config link**: makes `~/.config/nvim` point at the repo's `nvim/` folder.
   In the container the folder is already bind-mounted, so this step does
   nothing there. In WSL it creates a symlink. An existing, different config
   is moved to `~/.config/nvim.bak.<timestamp>` first, never deleted.
7. **Plugins**: `:Lazy! restore` (the versions in `nvim/lazy-lock.json`),
   then `:Lazy! sync`.
8. **Language servers and tools**: `:MasonToolsInstallSync` installs the list
   in `nvim/lua/plugins/lsp.lua`.
9. **jdtls fallback**: Mason's jdtls entry sometimes points at an Eclipse
   snapshot file that has already been deleted (this was the case in December
   2026). When Mason fails, the script installs the latest jdtls milestone from
   download.eclipse.org instead, checks its SHA-256, and puts it in
   `~/.local/share/nvim/jdtls`. `nvim/ftplugin/java.lua` looks there when
   Mason's copy is missing.
10. **Tree-sitter parsers**: installs the parsers listed in
   `nvim/lua/config/parsers.lua` and waits for them to finish.
11. **Check**: lists every expected tool as `ok` or `MISSING`. If anything is
   missing, the script exits with status 1.

## What gets installed

| Language | Server (Mason package) | Started by |
| --- | --- | --- |
| Kotlin | `kotlin-lsp` (JetBrains, brings its own Java runtime) | kotlin.nvim |
| Java | `jdtls` (+ `java-debug-adapter`, `java-test`) | nvim-jdtls (`ftplugin/java.lua`) |
| Rust | `rust-analyzer` from rustup (not Mason) | rustaceanvim |
| Python | `pyright` | mason-lspconfig |
| TypeScript / JavaScript | `typescript-language-server` | mason-lspconfig |
| Tailwind CSS | `tailwindcss-language-server` (starts only in projects with a Tailwind config) | mason-lspconfig |
| Lua | `lua-language-server`, `stylua` | mason-lspconfig |
| Bash | `bash-language-server`, `shfmt` | mason-lspconfig |
| JSON | `json-lsp` | mason-lspconfig |
| YAML | `yaml-language-server` | mason-lspconfig |
| SQL | `sqls`, release binary in `/usr/local/bin` (not Mason) | `vim.lsp.enable` in `lsp.lua` |
| XML | `lemminx` | mason-lspconfig |

Formatters and linters (used on save, see `nvim/README.md`):

| Tool (Mason package) | Used for |
| --- | --- |
| `ktlint` | Kotlin formatting and style lint |
| `detekt` | Kotlin code-smell lint |
| `ruff` | Python formatting, import sorting, lint (as a language server) |
| `prettierd` | TS/JS/CSS/HTML/JSON/YAML formatting |
| `stylua`, `shfmt` | Lua and shell formatting |
| `shellcheck` | Shell lint (through bash-language-server) |
| `hadolint` | Dockerfile lint |
| `vscode-spring-boot-tools` | Spring Boot language server for `application*.properties` / `.yml` |
| `rustfmt` (from rustup) | Rust formatting |

To add a language, put its Mason package name in the `tools` list in
`nvim/lua/plugins/lsp.lua` and its parser in `nvim/lua/config/parsers.lua`,
then run the script again.

Without a database connection, sqls only offers SQL keyword completion and
formatting. Table and column completion needs a connection. Until one is set up
(the Docker database step), it shows `no database connection` when you open a
`.sql` file. That message is harmless. A connection goes in
`~/.config/sqls/config.yml`, see the [sqls README](https://github.com/sqls-server/sqls#configuration).

## Where things go

| Path | Content |
| --- | --- |
| `~/.local/share/nvim/lazy` | Plugins |
| `~/.local/share/nvim/mason` | Language servers and tools |
| `~/.local/share/nvim/jdtls` | jdtls fallback (only if Mason failed) |
| `~/.local/share/nvim/site/parser` | Tree-sitter parsers |
| `~/.cache/nvim/jdtls/<project>-<hash>` | jdtls index for each project |
| `/usr/local/bin/tree-sitter` | tree-sitter CLI |
| `~/.cargo`, `~/.rustup` | Rust toolchain |
| `/usr/local/bin/sqls` | SQL language server |

In the container, `~/.local/share/nvim`, `~/.local/state/nvim` and
`~/.cache/nvim` are named Docker volumes. They survive `docker compose down`
and image rebuilds, so you only run the full setup once. `docker compose down -v`
deletes them.

## Troubleshooting

- **`MISSING <tool>`**: open `nvim` and run `:Mason` to see the install log
  for that package, or read `~/.local/state/nvim/mason.log`.
- **Kotlin server says its build expired**: kotlin-lsp builds have an expiry
  date. Run `:MasonUpdate`, then `:MasonInstall kotlin-lsp`.
- **Java project fails to import**: check `JAVA_HOME` (`echo $JAVA_HOME`) and
  that the JDK matches the project's toolchain version.
