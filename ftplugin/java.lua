-- Runs for every Java buffer: starts jdtls for a new project, or attaches the
-- buffer to the server that already runs for its project.
local jdtls_dir = vim.fn.stdpath("data") .. "/mason/packages/jdtls"
local launcher = vim.fn.glob(jdtls_dir .. "/plugins/org.eclipse.equinox.launcher_*.jar")
if launcher == "" then
  return -- Mason has not installed jdtls yet
end

-- The top of the project comes first, so all modules of a Maven or Gradle
-- project share one server.
local root_dir = vim.fs.root(0, {
  { "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts", ".git" },
  { "pom.xml", "build.gradle", "build.gradle.kts" },
}) or vim.fn.getcwd()

-- jdtls locks its data folder, so every project needs its own. The hash keeps
-- projects with the same folder name apart.
local data_dir = ("%s/jdtls/%s-%s"):format(
  vim.fn.stdpath("cache"),
  vim.fs.basename(root_dir),
  vim.fn.sha256(root_dir):sub(1, 8)
)

local lombok_path = vim.fn.expand("~/.local/share/nvim/lombok/lombok.jar")

require("jdtls").start_or_attach({
  cmd = {
    "java",
    "-Declipse.application=org.eclipse.jdt.ls.core.id1",
    "-Dosgi.bundles.defaultStartLevel=4",
    "-Declipse.product=org.eclipse.jdt.ls.core.product",
    "-Dlog.protocol=true",
    "-Dlog.level=ALL",
    "-Xmx1g",
    "--add-modules=ALL-SYSTEM",
    "--add-opens", "java.base/java.util=ALL-UNNAMED",
    "--add-opens", "java.base/java.lang=ALL-UNNAMED",
    "-javaagent:" .. lombok_path,
    "-jar", launcher,
    "-configuration", jdtls_dir .. "/config_linux",
    "-data", data_dir,
  },
  root_dir = root_dir,
  capabilities = vim.lsp.config["*"].capabilities, -- nvim-jdtls does not read "*" itself
})
