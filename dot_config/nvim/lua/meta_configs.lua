local M = {}

local sys = vim.loop.os_uname().sysname

local function linux_id()
  local f = io.open("/etc/os-release", "r")
  if not f then return nil end
  local id
  for line in f:lines() do
    id = line:match('^ID=(%S+)$')
    if id then break end
  end
  f:close()
  return id and id:gsub('"', "")
end

if sys == "Darwin" then
  M.llvm_bin = "/Users/jjasmine/Developer/igalia/llvm-project/build/bin/"
  M.clangir_repo = "/Users/jjasmine/Developer/igalia/clangir/"
  M.prebuilt_llvm_bin = "/Users/jjasmine/Developer/igalia/LLVM-20.1.7-macOS-ARM64/bin"

elseif sys == "Linux" then
  local distro = linux_id()

  if distro == "arch" or distro == "artix" then
    M.llvm_bin = "/home/jjasmine/Developer/igalia/llvm-project/build/bin/"
    M.clangir_repo = "/home/jjasmine/Developer/igalia/clangir/"
    M.prebuilt_llvm_bin = "/home/jjasmine/Developer/LLVM-21.1.2-Linux-X64/bin/"

  elseif distro == "ubuntu" or distro == "debian" then
    M.llvm_bin = "/usr/bin/"
    M.clangir_repo = "/home/jjasmine/Developer/igalia/clangir/"
    M.prebuilt_llvm_bin = "/usr/bin"

  elseif distro == "nixos" then
    M.llvm_bin = "/home/jjasmine/Developer/igalia/llvm-project/build/bin/"
    M.clangir_repo = "/home/jjasmine/Developer/igalia/clangir/"
    M.prebuilt_llvm_bin = nil
    -- Pinned by home-manager (modules/linux/clangd.nix), which also bakes in the
    -- --query-driver globs. Absolute so dev shells on PATH can't swap it out.
    M.clangd_bin = vim.fn.expand("~/.local/bin/clangd")

  else
    error("Linux distro not recognized: " .. tostring(distro))
  end

else
  error("Unsupported OS: " .. sys)
end

return M

