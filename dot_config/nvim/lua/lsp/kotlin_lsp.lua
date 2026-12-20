---@brief
---
--- https://github.com/Kotlin/kotlin-lsp
---
--- Official JetBrains language server for Kotlin, based on IntelliJ IDEA
--- and its Kotlin plugin. Requires JDK 17+ on the PATH.

-- Not in nixpkgs; packaged in home-manager at
-- ~/.config/home-manager/modules/linux/kotlin-lsp/package.nix, which provides
-- `kotlin-lsp` (and `intellij-server`, the upstream launcher name).
--
-- Without --system-path the server creates a fresh /tmp/idea-system<rand>
-- on every launch (never cleaned up) and re-indexes from scratch.
local system_path = vim.fn.stdpath('cache') .. '/kotlin-lsp'

---@type vim.lsp.Config
return {
  cmd = { 'kotlin-lsp', '--stdio', '--system-path=' .. system_path },
  filetypes = { 'kotlin' },
  root_markers = {
    'settings.gradle',     -- Gradle (multi-project)
    'settings.gradle.kts', -- Gradle (multi-project)
    'pom.xml',             -- Maven
    'build.gradle',        -- Gradle
    'build.gradle.kts',    -- Gradle
    'workspace.json',      -- Used to integrate your own build system
    '.git',
  },
}
