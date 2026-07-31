---@brief
---
--- https://github.com/Kotlin/kotlin-lsp
---
--- Official JetBrains language server for Kotlin, based on IntelliJ IDEA
--- and its Kotlin plugin. Requires JDK 17+ on the PATH.

---@type vim.lsp.Config
return {
  cmd = { 'kotlin-lsp', '--stdio' },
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
