-- nvim-lint definition for detekt (Mason installs the CLI as `detekt`).
-- Runs on the saved file. Uses the project's detekt config if one exists.
-- A function, so the config lookup runs for each lint.
return function()
  local args = {}
  local root = vim.fs.root(0, { "settings.gradle.kts", "settings.gradle", "gradlew", ".git" })
  for _, rel in ipairs({ "config/detekt/detekt.yml", "detekt.yml", "config/detekt.yml" }) do
    local path = root and (root .. "/" .. rel)
    if path and vim.uv.fs_stat(path) then
      vim.list_extend(args, { "--config", path, "--build-upon-default-config" })
      break
    end
  end
  table.insert(args, "--input")

  return {
    cmd = "detekt",
    stdin = false,
    append_fname = true,
    args = args,
    stream = "stdout",
    ignore_exitcode = true,
    parser = require("lint.parser").from_pattern(
      "([^:]+):(%d+):(%d+): ([^[]+) %[(.+)%]",
      { "file", "lnum", "col", "message", "code" },
      nil,
      { source = "detekt", severity = vim.diagnostic.severity.WARN }
    ),
  }
end
