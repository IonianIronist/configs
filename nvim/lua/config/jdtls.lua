-- Starts (or attaches to) jdtls for the current buffer via nvim-jdtls.
-- Used for Java buffers (ftplugin/java.lua) and for Spring config files
-- (application*.yml / *.properties, see lua/plugins/spring.lua): the Spring
-- Boot language server gets the project classpath from jdtls, so jdtls must
-- run in Kotlin-only projects too when you edit their Spring config.
local M = {}

local function find_jdtls()
  local data = vim.fn.stdpath("data")
  -- Mason's jdtls first, then the fallback install from setup-nvim-deps.sh, then PATH.
  for _, candidate in ipairs({ data .. "/mason/bin/jdtls", data .. "/jdtls/bin/jdtls", "jdtls" }) do
    if vim.fn.executable(candidate) == 1 then return candidate end
  end
end

function M.start(bufnr)
  bufnr = bufnr or 0
  local ok, jdtls = pcall(require, "jdtls")
  if not ok then return end

  local jdtls_bin = find_jdtls()
  if not jdtls_bin then
    vim.notify("jdtls is not installed. Run scripts/setup-nvim-deps.sh", vim.log.levels.WARN)
    return
  end

  local root_dir = vim.fs.root(bufnr, { "settings.gradle.kts", "settings.gradle", "gradlew", "mvnw", "pom.xml", ".git" })
  if not root_dir then return end
  -- One jdtls workspace (index) per project
  local workspace = vim.fn.stdpath("cache") .. "/jdtls/" .. vim.fn.fnamemodify(root_dir, ":t")
    .. "-" .. vim.fn.sha256(root_dir):sub(1, 8)

  local mason = vim.fn.stdpath("data") .. "/mason"
  local bundles = {}
  -- Debug and test support (java-debug-adapter, java-test)
  vim.list_extend(bundles, vim.fn.glob(mason .. "/share/java-debug-adapter/com.microsoft.java.debug.plugin.jar", true, true))
  vim.list_extend(bundles, vim.fn.glob(mason .. "/share/java-test/*.jar", true, true))
  -- Spring Boot extensions (bean/annotation completion, classpath for the Spring LS)
  local has_sb, spring_boot = pcall(require, "spring_boot")
  if has_sb then vim.list_extend(bundles, spring_boot.java_extensions()) end

  local capabilities = vim.lsp.protocol.make_client_capabilities()
  local has_blink, blink = pcall(require, "blink.cmp")
  if has_blink then capabilities = blink.get_lsp_capabilities() end

  jdtls.start_or_attach({
    cmd = { jdtls_bin, "-data", workspace },
    root_dir = root_dir,
    capabilities = capabilities,
    settings = {
      java = {
        signatureHelp = { enabled = true },
        inlayHints = { parameterNames = { enabled = "all" } },
      },
    },
    init_options = { bundles = bundles },
  }, { bufnr = bufnr })
end

return M
