---@type vim.lsp.Config
return {
  cmd = { 'jdtls' },
  filetypes = { 'java' },
  root_markers = {
    '.git',
    'pom.xml',
    'build.gradle',
    'build.gradle.kts',
  },
  settings = {
    java = {
      configuration = {
        runtimes = {
          { name = 'JavaSE-21', path = os.getenv('JAVA_HOME') or '' },
        },
      },
    },
  },
}
