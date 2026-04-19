{ ... }:
{
  # work's .bazelversion pins 9.0.0 but nixpkgs only ships 9.0.1; pin
  # bazelisk to the available version so `bazel` in any nix shell picks it
  # up without the "bazel version not found" error.
  home.sessionVariables = {
    USE_BAZEL_VERSION = "9.0.1";
  };
}
