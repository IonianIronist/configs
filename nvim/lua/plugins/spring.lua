-- Spring Boot: completion, hover, validation and go-to-definition for
-- application*.properties / application*.yml keys, plus Spring bean and
-- annotation help in Java. Uses the Spring Boot language server from the
-- VS Code Spring Boot Tools (Mason package `vscode-spring-boot-tools`).
local function is_spring_config(path)
  local name = vim.fs.basename(path)
  return name:match("^application.*%.ya?ml$") or name:match("^application.*%.properties$")
    or name:match("^bootstrap.*%.ya?ml$") or name:match("^bootstrap.*%.properties$")
end

return {
  {
    "JavaHello/spring-boot.nvim",
    ft = { "java", "yaml", "jproperties" },
    dependencies = { "mfussenegger/nvim-jdtls" },
    opts = {
      -- Only start in real Spring Boot projects
      project_filter = function(root_dir)
        return require("spring_boot.util").has_spring_boot_dependency(root_dir)
      end,
    },
    config = function(_, opts)
      require("spring_boot").setup(opts)

      -- The Spring LS reads the project classpath through jdtls, so start jdtls
      -- for Spring config files too (in a Kotlin project nothing else would).
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_spring_jdtls", { clear = true }),
        pattern = { "yaml", "jproperties" },
        callback = function(args)
          if is_spring_config(vim.api.nvim_buf_get_name(args.buf)) then
            require("config.jdtls").start(args.buf)
          end
        end,
      })
      -- Also for the buffer that triggered loading this plugin
      local buf = vim.api.nvim_get_current_buf()
      if is_spring_config(vim.api.nvim_buf_get_name(buf)) then
        require("config.jdtls").start(buf)
      end
    end,
  },
}
