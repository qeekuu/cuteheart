-- The Java server. The official package points to a snapshot, and Eclipse deletes
-- those after a while. This one points to a release ("milestone"), which stays.
-- To update it, change both values to the newest ones from
-- https://download.eclipse.org/jdtls/milestones/
local version, build = "1.64.0", "202612071418"

local function download(target, config)
  return {
    target = target,
    files = {
      ["jdtls.tar.gz"] = ("https://download.eclipse.org/jdtls/milestones/%s/jdt-language-server-%s-%s.tar.gz"):format(
        version, version, build
      ),
      ["lombok.jar"] = "https://projectlombok.org/downloads/lombok.jar",
    },
    config = config,
  }
end

return {
  schema = "registry+v1",
  name = "jdtls",
  description = "Java language server.",
  homepage = "https://github.com/eclipse/eclipse.jdt.ls",
  licenses = { "EPL-2.0" },
  languages = { "Java" },
  categories = { "LSP" },
  source = {
    id = "pkg:generic/eclipse/eclipse.jdt.ls@v" .. version,
    download = {
      download({ "darwin_x64", "darwin_arm64" }, "config_mac/"),
      download("linux", "config_linux/"),
      download("win", "config_win/"),
    },
  },
  bin = { jdtls = "python:bin/jdtls" },
  neovim = { lspconfig = "jdtls" },
}
