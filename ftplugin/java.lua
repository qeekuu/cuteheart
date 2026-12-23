-- Runs for every Java buffer: starts jdtls for a new project, or attaches the
-- buffer to the server that already runs for its project.
local jdtls_dir = vim.fn.stdpath("data") .. "/mason/packages/jdtls"
local launcher = vim.fn.glob(jdtls_dir .. "/plugins/org.eclipse.equinox.launcher_*.jar")
if launcher == "" or vim.fn.executable("java") == 0 then
  return -- Mason has not installed jdtls yet, or there is no Java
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

-- jdtls ships one configuration folder per system: config_linux, config_mac_arm...
local system = vim.fn.has("win32") == 1 and "win" or vim.fn.has("mac") == 1 and "mac" or "linux"
local is_arm = vim.list_contains({ "arm64", "aarch64" }, vim.uv.os_uname().machine)
if is_arm and system ~= "win" then
  system = system .. "_arm"
end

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
    "-javaagent:" .. jdtls_dir .. "/lombok.jar", -- Mason installs it with jdtls
    "-jar", launcher,
    "-configuration", jdtls_dir .. "/config_" .. system,
    "-data", data_dir,
  },
  root_dir = root_dir,
  capabilities = vim.lsp.config["*"].capabilities, -- nvim-jdtls does not read "*" itself
})
