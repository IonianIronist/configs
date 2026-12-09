# Neovim config

This is a port of the old Packer-based `~/.config/nvim/init.lua`, updated for
Neovim 0.12 and with Java and Kotlin support added. Your keymaps and the look
are unchanged. Dependencies are installed by `nvim/scripts/setup-nvim-deps.sh`.

## Layout

| File | Content |
| --- | --- |
| `init.lua` | Leader key, loads everything below |
| `lua/config/options.lua` | Editor options, clipboard (OSC 52), diagnostics |
| `lua/config/keymaps.lua` | Keymaps that don't belong to a plugin, macro `@q` |
| `lua/config/autocmds.lua` | Yank highlight, reopen at last position, LSP keymaps |
| `lua/config/lazy.lua` | lazy.nvim bootstrap |
| `lua/config/parsers.lua` | Tree-sitter parsers to install |
| `lua/plugins/*.lua` | One file per area: ui, editor, completion, treesitter, lsp, format, java, spring, rust |
| `lua/config/jdtls.lua` | Starts jdtls (Java files and Spring config files) |
| `lua/config/detekt_linter.lua` | detekt definition for nvim-lint |
| `ftplugin/java.lua` | Starts jdtls for Java buffers, Java keymaps |
| `lazy-lock.json` | Pinned plugin versions (commit it) |

## Keymaps

Leader is `Space`.

| Keys | Action |
| --- | --- |
| `<Leader>m` / `<Leader>v` | Harpoon: mark file / menu |
| `<Leader>a s d u i` | Harpoon: go to file 1 to 5 |
| `<Leader>h j k l` | Move between windows |
| `<Leader>t` | NERDTree |
| `-` | Oil: edit the parent directory as a buffer (new) |
| `tn` / `th` / `tl` | New tab / previous / next |
| `ff` / `fg` / `fb` | Telescope: files / grep / buffers |
| `<Leader>xx` `xw` `xd` | Trouble: diagnostics / workspace / buffer |
| `F7` `F8` `F9` `F10` | Floaterm: toggle / next / new / kill |
| `ii` (insert) | Escape |
| `Ctrl-s` (insert) | Save |
| `]m [m ]M [M` | Next / previous function start / end |
| `]] [[ ][ []` | Next / previous class start / end |
| `<Leader>e`, `[d`, `]d`, `<Leader>q` | Diagnostic float / previous / next / loclist |
| `gd gD gi gr K <C-k>` | LSP: definition / declaration / implementation / references / hover / signature |
| `<Leader>rn` `<Leader>ca` `<Leader>D` | LSP: rename / code action / type definition |
| `<Leader>f` | Format buffer (or selection) |
| `<Leader>uf` / `<Leader>uF` | Toggle format on save for this buffer / everywhere |
| `<Leader>cf` | Kotlin: fix the file with ktlint (slower, ~1.5 s) |
| `<Leader>wa wr wl` | LSP workspace folders |
| `<Leader>jo` `<Leader>jt` `<Leader>jT` | Java: organize imports / test method / test class |

Completion (blink.cmp, insert mode): `Ctrl-Space` show, `Ctrl-n`/`Ctrl-p` or
arrows to move, `Enter` to accept, `Ctrl-e` to close, `Ctrl-b`/`Ctrl-f` to
scroll the docs. The same as with the old nvim-cmp setup.

Kotlin buffers also get kotlin.nvim's commands, such as `:KotlinCodeActions`,
`:KotlinRunMain` and `:KotlinBuildLog` (see `:help kotlin.nvim.contents`).

## Format and lint on save

Saving a file formats it, then runs the linters. Results show up as normal
diagnostics (`<Leader>e`, `]d`, Trouble).

| Language | Formatter | Linter |
| --- | --- | --- |
| Kotlin | kotlin-lsp (IntelliJ's formatter); `<Leader>cf` runs ktlint's fixer | ktlint, detekt (both in the background) |
| Java | jdtls (Eclipse formatter) | jdtls |
| Python | ruff (also sorts imports) | ruff language server |
| TS / JS / CSS / HTML / JSON / YAML | prettierd | language servers |
| Lua | stylua | lua_ls |
| Shell | shfmt (4 spaces) | shellcheck through bashls |
| Rust | rustfmt | rust-analyzer |
| Dockerfile | none | hadolint |
| SQL, XML | the language server (sqls, lemminx) | the language server |

Config files the tools pick up from the project: `.editorconfig` (ktlint,
shfmt, prettier), `config/detekt/detekt.yml` or `detekt.yml` (detekt, on top
of its defaults), `ruff.toml`/`pyproject.toml`, `.prettierrc`, `stylua.toml`,
`rustfmt.toml`.

Kotlin is formatted by kotlin-lsp, which is already running, so a save takes
well under a second (about 75 ms, a bit more right after a large edit). ktlint
is not used as the save formatter because it starts a JVM each time and froze
the editor for about 1.5 s per save. Linters never block: they run in the
background after the file is written.

For ktlint's warnings to agree with the formatter, the project's
`.editorconfig` should set IntelliJ's style (the demo app has this):

```ini
[*.{kt,kts}]
ktlint_code_style = intellij_idea
max_line_length = 120
```

Without it, ktlint uses its stricter `ktlint_official` style and warns about
code the formatter considers fine.

Turn format on save off with `<Leader>uF` or `:FormatDisable` (`:FormatDisable!`
for the current buffer only), and back on with `:FormatEnable`. `:ConformInfo`
shows which formatter a buffer uses.

## Spring Boot config files

In `application*.properties` and `application*.yml` (also `bootstrap*`) you get
completion, hover docs, validation and go-to-definition for Spring Boot keys,
including your own `@ConfigurationProperties`. In Java files the same server
adds bean and annotation help. This uses the Spring Boot language server from
VS Code's Spring Boot Tools, through spring-boot.nvim, and only starts in
projects that depend on Spring Boot.

The server reads the project classpath through jdtls, so opening a Spring
config file also starts jdtls, even in a Kotlin-only project. The first time,
jdtls imports the Gradle project, which takes up to a minute before
completion shows up.

## What changed from the old config

| Old | New | Why |
| --- | --- | --- |
| packer.nvim | lazy.nvim | Packer is unmaintained |
| Harpoon v1 (`master`) | Harpoon 2 (`harpoon2` branch), same keys | v1 gets no more work |
| `lspconfig[x].setup{}`, `sumneko_lua`, `tsserver`, custom `emmet_ls` | `vim.lsp.config` / `vim.lsp.enable` through mason-lspconfig, `lua_ls` | Old API is deprecated and the server names were renamed |
| Servers installed by hand | Mason, through the setup script | Same versions on every machine |
| nvim-treesitter `master` with `configs.setup` and all parsers | `main` branch, selected parsers | `master` is frozen, and `main` is a rewrite with a new setup |
| Textobject moves `@funcion.outer`, duplicate `goto_previous_start` | `@function.outer`, `[M` and `[]` go to the previous end | The typo broke every function move, and the duplicate key dropped `[m` and `[[` |
| Trouble `TroubleToggle`, `workspace_diagnostics` | `Trouble diagnostics toggle` | Trouble v3 renamed its commands |
| lsp-inlayhints.nvim | Built-in `vim.lsp.inlay_hint` | Archived, and Neovim does this itself now |
| lsp-colors.nvim | Removed | Archived and no longer needed |
| nvim-cmp + cmp-* sources + lspkind | blink.cmp (v1), same keys | Your choice: faster, and has built-in icons and command-line completion |
| rust-tools.nvim | rustaceanvim, with rust-analyzer from rustup | rust-tools is archived |
| PHP, Svelte, Prisma, C, C#, Go, HTML/emmet servers | Removed | Not needed in the work environment. Python (pyright), TypeScript (ts_ls), Tailwind and Rust are kept |
| 6 unused colorschemes | Removed | Only tokyonight (moon, transparent) was active |
| `kyazdani42/nvim-web-devicons` | `nvim-tree/nvim-web-devicons` | Repo moved |
| `clipboard+=unnamedplus` | `unnamedplus` with OSC 52 when there is no display | The container has no clipboard. OSC 52 sends yanks to the terminal, which puts them on the Windows clipboard |
| `exrc` + `secure=false` | `exrc` only | Neovim now asks before trusting a local config file (`:trust`) |
| `vim.loop`, `nvim_buf_set_option`, `vim.highlight`, `diagnostic.goto_*` | `vim.uv`, `vim.bo`, `vim.hl`, `diagnostic.jump` | Deprecated APIs |

Languages: Kotlin, Java, Python, TypeScript/JavaScript, Tailwind CSS, Rust,
Lua, Bash, JSON, YAML, SQL and XML.

Also added: conform.nvim and nvim-lint (format and lint on save), spring-boot.nvim (Spring config files), nvim-jdtls (Java), kotlin.nvim (Kotlin), oil.nvim (needed by
kotlin.nvim), which-key (shows pending keymaps), and telescope-fzf-native
(faster sorting). The plugins that were kept work the same as before: lualine,
luatab, neoscroll, floaterm, NERDTree with vim-devicons, vim-gitgutter,
vim-cool, autopairs, LuaSnip (now used by blink.cmp), telescope, nvim-dap.

## Terminal

Two settings depend on the terminal. Both are on by default, and off
automatically inside WSL:

| Setting | Default | Turn on or off with |
| --- | --- | --- |
| Icons (needs a Nerd Font in the terminal) | on, off in WSL | `export NVIM_NERD_FONT=1` or `0` |
| Transparent background (terminal background shows through) | on, off in WSL | `export NVIM_TRANSPARENT=1` or `0` |

Without a Nerd Font, file icons are left out, the status line uses plain
separators, and the completion menu shows the kind as text ("Function").
Transparency is off in WSL because the theme's colors are made for a dark
background; on a light terminal everything except the cursor line became
unreadable. With it off, Neovim draws tokyonight's own dark background.

Copying to the Windows clipboard works in any terminal with OSC 52 support,
which includes Windows Terminal. To paste from Windows, use the terminal's
paste shortcut (`Ctrl+Shift+V`).
