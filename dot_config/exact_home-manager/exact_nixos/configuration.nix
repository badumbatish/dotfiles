# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

let
  # /bin/bash for hardcoded shebangs and bazel actions. NixOS bash is compiled
  # with a default PATH of /no-such-path, so when an action provides an env
  # without PATH (e.g. bazel ctx.actions.run_shell with explicit env), command
  # lookup finds nothing. This wrapper substitutes an FHS PATH in that case,
  # matching what bash's built-in default does on conventional distros.
  fhsBash = pkgs.writeScriptBin "bash" ''
    #!${pkgs.bashInteractive}/bin/bash
    if [ -z "''${PATH:-}" ] || [ "$PATH" = "/no-such-path" ]; then
      export PATH=/usr/bin:/bin:/usr/local/bin
    fi
    exec ${pkgs.bashInteractive}/bin/bash "$@"
  '';
in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Hang diagnostics: panic on lockups so the trace lands in EFI pstore
  # (/sys/fs/pstore after reboot), and enable full SysRq so Alt+SysRq+w
  # can dump blocked tasks during a freeze.
  boot.kernel.sysctl = {
    "kernel.sysrq" = 1;
    "kernel.softlockup_panic" = 1;
    "kernel.hardlockup_panic" = 1;
    "kernel.panic" = 30;
  };

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Los_Angeles";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # This machine must stay reachable over SSH: never sleep.
  # GDM's greeter otherwise suspends after ~20 min at the login screen
  # (e.g. after a power-blip reboot), and masking the targets blocks
  # every other path (GNOME, logind, manual systemctl suspend).
  services.displayManager.gdm.autoSuspend = false;
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # Run the graph at a fixed 384 kHz for the Fosi Audio K7 DAC. Everything
    # is resampled up to this rate. Devices that can't do 384 kHz (Elgato mic,
    # UGREEN capture) are resampled by PipeWire, so they keep working.
    extraConfig.pipewire."92-high-sample-rates" = {
      "context.properties" = {
        "default.clock.rate" = 384000;
        "default.clock.allowed-rates" = [ 384000 ];
      };
    };

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  programs.zsh.enable = true;

  users.users.jjasmine = {
    isNormalUser = true;
    description = "Jasmine Tang";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" ];
    # Keep the systemd --user manager (and the gnome-keyring it starts) alive
    # without an active login, so an unlocked keyring stays unlocked across
    # SSH disconnects until reboot.
    linger = true;
    packages = with pkgs; [
    #  thunderbird
    ];
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # ccache for the work_nix dev loop (nix build --arg ccache true).
  # Both halves are required: programs.ccache only creates the cache dir
  # (systemd.tmpfiles, 0770 root:nixbld) and the nix-ccache stats wrapper
  # — it does NOT touch the sandbox, so without extra-sandbox-paths the
  # directory is invisible inside builds and every lookup misses silently.
  programs.ccache.enable = true;
  nix.settings.extra-sandbox-paths = [ config.programs.ccache.cacheDir ];

  # The NixOS module has no size or sloppiness option, so ccache would fall back to its
  # 5G default and evict a single work build's objects. ccache reads
  # $CCACHE_DIR/ccache.conf as its primary config, and CCACHE_DIR is the
  # dir above, so dropping the file in there covers every build that uses
  # this cache. 10-ccache.conf sorts after the module's own 00-nixos.conf
  # rule, so the 0770 root:nixbld dir already exists when this runs.
  systemd.tmpfiles.settings."10-ccache"."${config.programs.ccache.cacheDir}/ccache.conf"."f+" = {
    mode = "0660";
    user = config.programs.ccache.owner;
    group = config.programs.ccache.group;
    argument = "max_size = 20G\nsloppiness = time_macros,include_file_mtime,include_file_ctime,pch_defines,locale";
  };

  # Run generic dynamically linked binaries (e.g. bazelisk-downloaded bazel).
  programs.nix-ld.enable = true;
  # libcrypt.so.1 for SPEC CPU2017's prebuilt tools (specperl, specpp, runcpu).
  programs.nix-ld.libraries = [ pkgs.libxcrypt-legacy ];

  # Niri scrollable-tiling Wayland compositor (session appears in GDM).
  programs.niri.enable = true;

  # Real /bin/bash (wrapper, see fhsBash above) so hardcoded shebangs
  # (#!/bin/bash) work, e.g. bazel external-repo scripts like toolchains_llvm
  # cc_wrapper.sh. envfs does NOT work here: bazel runs actions with
  # PATH=/bin:/usr/bin:/usr/local/bin, and envfs resolves from the calling
  # process's PATH, which contains no real entries in that case.
  # Also populate /usr/bin with coreutils and common tools for bazel actions
  # that set an explicit env (ctx.actions.run_shell with env=...): those get
  # the hardcoded PATH above and ignore --action_env, so the tools must
  # physically exist in /usr/bin (e.g. cat in bazel's merge_licenses rule).
  systemd.tmpfiles.rules = [
    "L+ /bin/bash - - - - ${fhsBash}/bin/bash"
  ] ++ map (tool: "L+ /usr/bin/${tool} - - - - /run/current-system/sw/bin/${tool}") (
    [ "bash" "sh" "sed" "grep" "awk" "find" "xargs" "diff" "cmp" "tar" "gzip" ]
    ++ builtins.attrNames (builtins.readDir "${pkgs.coreutils}/bin")
  );

  # NVIDIA proprietary driver for the RTX 5070 Ti (nouveau can't game).
  # Blackwell (RTX 50xx) requires the open kernel modules.
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;

    # Was on the default `stable` branch (595.84), which wedged niri's render
    # path roughly once per session: `NVRM: Xid 69 ... name=niri, Class Error,
    # Class 0000ce97` -- a graphics-engine class error on the Blackwell 3D
    # class. The compositor process survives it (it keeps answering its IPC
    # socket) and the machine stays up, but nothing presents to the screen
    # again, so it looks like a total freeze and only SSH gets you back in.
    #
    # R610 fixed a batch of exactly this shape -- VK_DEVICE_LOST/Xid crashes
    # and lingering Vulkan semaphore bugs. The one known R610 regression is
    # broken VRR, reported on this same card; we run the AW3225QF with VRR
    # disabled, so it does not apply here.
    #
    # `branch` rather than `package`: the nixpkgs module recommends it, and it
    # keeps the driver build matched to boot.kernelPackages automatically.
    branch = "new_feature"; # 610.57.04
  };

  # Take GTK4 off its Vulkan renderer.
  #
  # gtk4 is 4.22.x here, which defaults to the Vulkan backend, so every GTK4
  # app renders through Vulkan -- and Nautilus logs a swapchain rebuild
  # (`vkAcquireNextImageKHR ... VK_ERROR_OUT_OF_DATE_KHR`) before the Xid in
  # every boot we have logs for. NVIDIA documented a 595-series bug where
  # repeatedly resizing Vulkan windows produced an Xid plus VK_DEVICE_LOST,
  # which is the same fingerprint.
  #
  # This is belt-and-braces alongside the driver bump above, not a confirmed
  # cause -- the ordering held in all three boots but one gap was ~30min. It
  # is also the cheap half of the pair: drop this line first if you want to
  # find out whether 610 alone is enough.
  #
  # NOTE: 4.22 accepts "Cairo", "opengl" and "vulkan" -- the old "ngl" name is
  # gone, and an unrecognised value silently falls back to the default.
  environment.sessionVariables.GSK_RENDERER = "opengl";

  # Steam with 32-bit graphics/audio support pulled in automatically.
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
  };
  hardware.graphics.enable32Bit = true;

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
  #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #  wget
    # niri auto-spawns this for X11 apps (Steam, etc.) and sets DISPLAY.
    xwayland-satellite
    # Inspect/repair the UEFI NVRAM boot entries (stale entries from previous
    # OS installs are not cleaned up by the systemd-boot installer).
    efibootmgr
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    settings.PermitRootLogin = "no";
  };

  services.tailscale.enable = true;
  # Trust traffic arriving over the tailnet.
  networking.firewall.trustedInterfaces = [ "tailscale0" ];

  # Opens UDP 60000-61000 in the firewall for mosh sessions.
  programs.mosh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

}
