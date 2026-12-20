-- Install: pipx install 'python-lsp-server[all]' --system-site-packages
return {
  settings = {
    pylsp = {
      plugins = {
        jedi = {
          environment = "/usr/bin/python3",
        },
      },
    },
  },
}
