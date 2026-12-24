# et:s Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  inputs,
  config,
  lib,
  pkgs,
  nixgl,
  pkgs-unstable,
  stylix,
  ...
}:

let
  morePerfectDosVga = pkgs.stdenvNoCC.mkDerivation {
    pname = "more-perfect-dos-vga";
    version = "1.0";
    src = pkgs.fetchurl {
      url = "https://laemeur.sdf.org/fonts/MorePerfectDOSVGA.ttf";
      hash = "sha256-97DQdPCKur54H45t4YH6rtQX0/7jFow6vDwXeqv3is0=";
    };
    dontUnpack = true;
    installPhase = ''
      install -Dm644 "$src" "$out/share/fonts/truetype/MorePerfectDOSVGA.ttf"
    '';
  };
in
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./nbfc.nix
    # ./vim.nix
    ./nvidia.nix
    # ./nvidia-powersave.nix
    ./virt-manager.nix
    ./virtualbox.nix
    ./file-system.nix
    # ./overlays.nix
    ./auto-cpufreq.nix
    # ./nginx.nix
    # ./openvswitch.nix
    # ./nginx-simple.nix
    inputs.home-manager.nixosModules.home-manager
    # inputs.catppuccin.nixosModules.catppuccin
    # ./moodle.nix
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.trusted-users = [
    "root"
    "rizqirazkafi"
  ];
  nix.package = pkgs.nixVersions.stable;
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs pkgs-unstable; };
    users.rizqirazkafi = import ../home.nix;
  };
  programs.tmux = {
    enable = true;
    package = pkgs.tmux.override { withSixel = true; };
    extraConfig = ''
      set -g allow-passthrough on
      set -as terminal-features ",*:sixel"
      set-option -sa terminal-overrides ",xterm*:Tc"
      set-option -sa terminal-overrides ",alacritty:RGB"
      unbind C-b
      set -g prefix C-Space
      bind C-Space send-prefix
      set -g mouse
      set -g base-index 1 
      set -g pane-base-index 1
      set -g mode-keys vi
      bind -T copy-mode-vi y send-keys -X copy-pipe-and-cancel 'xclip -in -selection clipboard'
    '';
    plugins = with pkgs.tmuxPlugins; [
      sensible
      vim-tmux-navigator
    ];
  };

  stylix.polarity = "dark";
  stylix.base16Scheme = {
    scheme = "DOS Blue";
    author = "Classic CGA/VGA";
    base00 = "000a7e"; # Deep DOS royal blue background (matches vim/btop panels)
    base01 = "000658"; # Darker navy status bars / sidebars
    base02 = "007a7a"; # Classic DOS teal selection highlight
    base03 = "6688cc"; # Comments / muted blue-gray
    base04 = "c0c0c0"; # Classic DOS light gray
    base05 = "eeeeee"; # Default foreground
    base06 = "ffffff"; # Bright white
    base07 = "ffffff";
    base08 = "ff5555"; # CGA bright red
    base09 = "ffaa00"; # Amber / orange
    base0A = "ffff55"; # CGA bright yellow
    base0B = "77e5b5"; # DOS mint-green (matches btop graph accent)
    base0C = "55ffff"; # CGA bright cyan
    base0D = "55aaff"; # Bright sky blue
    base0E = "ff55ff"; # CGA bright magenta
    base0F = "008080"; # Classic DOS teal
  };

  stylix.enable = true;

  stylix.targets = {
    # lightdm.enable = true;
    qt.enable = false;
    gtk.enable = true;
    gtksourceview.enable = true;
  };

  stylix.icons = {
    enable = true;
    package = pkgs.chicago95;
    dark = "Chicago95";
    light = "Chicago95";
  };

  stylix.fonts = {
    monospace = {
      package = morePerfectDosVga;
      name = "More Perfect DOS VGA";
    };
  };

  # Bootloader.
  boot.loader.systemd-boot.enable = false;
  # boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
    useOSProber = true;
    configurationLimit = 5;
    #  # efiInstallAsRemovable = true;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  # boot.loader.efi.efiSysMountPoint = "/boot/efi";
  boot.loader.efi.efiSysMountPoint = "/boot";
  boot.supportedFilesystems = [ "ntfs" ];
  boot.kernelModules = [ "kvm-intel" ];
  # boot.kernelPackages = pkgs.linuxPackages_latest;
  # boot.plymouth.enable = true;
  # boot.plymouth.catppuccin.enable = true;
  # boot.plymouth.catppuccin.flavor = "mocha";

  networking.hostName = "nixos-laptop"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  # boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

  # networking.hosts = {
  #   "127.0.0.1" = [ "phpdemo.local" "myhome.local" "moodle.local" ];
  #   "192.168.30.20" = [ "personal-cloud.local" ];
  #   "192.168.192.124" = [ "personal-cloud.local" ];
  # };

  programs.dconf.enable = true; # virt-manager requires dconf to remember settings
  # Enable networking
  networking.networkmanager = {
    enable = true;
    plugins = with pkgs; [ networkmanager-openvpn ];
  };

  # Enable network manager applet
  programs.nm-applet.enable = true;

  # Appimage support
  programs.appimage.enable = true;
  programs.appimage.binfmt = true;

  # Enable noise torch
  # programs.noisetorch.enable = true;

  # Enable legacy PPTP module
  # services.pptpd.enable = true;
  services.power-profiles-daemon.enable = false;
  # services.sunshine = {
  #   enable = true;
  # };
  # Enable bluetooth
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;
  _class = "nixos";

  services.tailscale.enable = true;
  services.ratbagd.enable = true; # for piper mouse config
  services.input-remapper.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Jakarta";
  time.hardwareClockInLocalTime = true;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "id_ID.UTF-8";
    LC_IDENTIFICATION = "id_ID.UTF-8";
    LC_MEASUREMENT = "id_ID.UTF-8";
    LC_MONETARY = "id_ID.UTF-8";
    LC_NAME = "id_ID.UTF-8";
    LC_NUMERIC = "id_ID.UTF-8";
    LC_PAPER = "id_ID.UTF-8";
    LC_TELEPHONE = "id_ID.UTF-8";
    LC_TIME = "id_ID.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;
  services.xserver.dpi = 96;
  services.libinput = {
    enable = true;
    touchpad.accelProfile = "flat";
  };

  services.xserver = {
    windowManager = {
      i3 = {
        enable = true;
        extraPackages = with pkgs; [
          dmenu # application launcher most people use
          i3status # gives you the default i3 status bar
          i3lock # default i3 screen locker
          i3blocks # if you are planning on using i3blocks over i3status
          devour # swallow window
          xwinwrap
          xsecurelock
          pkgs-unstable.mpvpaper
          rofi
        ];
        updateSessionEnvironment = true;
      };
    };

    desktopManager = {
      xterm.enable = false;
      xfce = {
        enable = true;
        noDesktop = false;
        enableXfwm = true;
      };
    };
  };
  services.displayManager = {
    # lightdm = {
    #   enable = true;
    #   greeters.gtk.enable = true;
    # };
    ly = {
      enable = true;
      settings = {
        animation = "dur_file";
        dur_file_path = "${./ly-animation/blackhole-smooth-240x67.dur}";
        battery_id = "BAT1";
        full_color = true;
      };
    };
  };

  # Enable flatpak
  services.flatpak.enable = true;
  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  # sound.enable = true;
  services.pulseaudio.enable = false;
  services.pulseaudio.package = pkgs.pulseaudioFull;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber = {
      enable = true;
      package = pkgs.wireplumber;
    };
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.rizqirazkafi = {
    isNormalUser = true;
    description = "rizqirazkafi";
    extraGroups = [
      "networkmanager"
      "wheel"
      "libvirtd"
      "video"
      "dialout"
      "ubridge"
      "kvm"
      "wireshark"
      "docker"
      "nginx"
      "adbusers"
    ];
    packages = with pkgs; [
      # inputs.zen-browser.packages."${system}".default
    ];
    # homeM"755";
  };

  environment.variables = {
    # LD_LIBRARY_PATH = "${pkgs.libglvnd}/lib";
    # JAVA_HOME = "${pkgs.jdk21}";
    # __GLX_VENDOR_LIBRARY_NAME = "mesa";
  };
  # environment.etc."distrobox/distrobox.conf".text = ''
  #   container_additional_volumes="/nix/store:/nix/store:ro /etc/profiles/per-user:/etc/profiles/per-user:ro /etc/static/profiles/per-user:/etc/static/profiles/per-user:ro"
  # '';
  programs.bash.shellInit = ''
    export LS_COLORS+=":ow=01;33";
  '';
  programs.bash.shellAliases = {
    fastfetch = "fastfetch --thread 2";
  };

  hardware.acpilight.enable = true;
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
      xfce4-whiskermenu-plugin
    ];
  };
  # environment.shellInit = ''
  #   [ -n "$DISPLAY" ] && xhost +si:localuser:$USER || true
  # '';

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # libxslt
    libva-utils
    efibootmgr
    keepassxc
    # zerotierone
    openvpn
    proton-vpn
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    ripgrep
    htop
    fastfetch
    unzip
    stow
    lm_sensors
    arandr
    piper # for mouse config
    wget
    interception-tools
    git
    xclip
    gnome-keyring
    pkgs-unstable.nautilus
    adwaita-icon-theme
    gnome-shell
    polkit_gnome
    alacritty
    persepolis
    # gcc.cc.libgcc
    # gcc_multi
    # gcc13
    # boost
    i3
    i3status
    i3status-rust
    libnotify # Notification daemon
    playerctl
    pamixer
    # HYPRLAND
    brightnessctl
    # rofi
    pkgs-unstable.picom
    feh
    bridge-utils
    libvirt
    # pkgs-unstable.pcmanfm
    vlc
    # ffmpeg
    # (pkgs.ffmpeg.override { withNvenc = true; })
    mpv
    # mplayer
    zathura
    yazi
    fzf
    pkgs-unstable.presenterm
    pandoc
    # marp-cli
    terminus_font
    terminus_font_ttf
    poppins
    jq
    # Graphics and Video
    flameshot # screenshot tool
    nomacs # image viewer
    pkgs-unstable.yt-dlp
    # Office Suite
    texliveFull
    texlab
    pkgs-unstable.mendeley
    beamerpresenter
    libreoffice
    # Networking
    scrcpy
    nmap
    inetutils
    vnstat # monitor network
    remmina
    gnomeExtensions.remmina-search-provider
    xhost
    # Tool for Nvidia
    lshw
    nvtopPackages.nvidia
    inputs.antigravity-nix.packages."x86_64-linux".default
    inputs.antigravity-nix.packages."x86_64-linux".google-antigravity-cli
    # Audio
    easyeffects
    pavucontrol
    # Development
    wl-clipboard
    libX11
    libX11.dev
    zlib
    pkgs-unstable.devenv
    # etc
    curl
    openssl
    gparted
    polkit
    xdotool
    baobab
    # wineWowPackages.stable
    # winetricks
  ];
  programs.obs-studio = {
    enable = true;
    package = pkgs.obs-studio.override { cudaSupport = true; };
  };
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    curl
    bash
    vulkan-loader
    stdenv.cc.cc.lib
    zlib
    glib
    libX11
    libXcursor
    libXrandr
    libXi
    libXinerama
    libXrender
    libXext
    libXxf86vm
    libGL
    libGLU
    mesa
    wayland
    libxkbcommon
    alsa-lib
  ];
  fonts.packages = with pkgs; [
    morePerfectDosVga
    nerd-fonts.symbols-only
    nerd-fonts.terminess-ttf
    nerd-fonts._3270
    poppins
  ];
  fonts.fontconfig.subpixel.rgba = "rgb";
  fonts.fontconfig.localConf = ''
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <match target="font">
        <test name="family" compare="eq">
          <string>More Perfect DOS VGA</string>
        </test>
        <test name="pixelsize" compare="eq">
          <double>16</double>
        </test>
        <edit name="antialias" mode="assign"><bool>false</bool></edit>
        <edit name="hinting" mode="assign"><bool>false</bool></edit>
      </match>
      <match target="font">
        <test name="family" compare="contains">
          <string>Cozette</string>
        </test>
        <edit name="antialias" mode="assign"><bool>false</bool></edit>
        <edit name="hinting" mode="assign"><bool>false</bool></edit>
      </match>
    </fontconfig>
  '';

  # Enable docker with rootles
  users.extraGroups.vboxusers.members = [ "rizqirazkafi" ];

  # Swap capslock with Escape and Ctrl key
  services.interception-tools = {
    enable = true;
    plugins = with pkgs; [ interception-tools-plugins.caps2esc ];
    udevmonConfig = ''
      - JOB: "${pkgs.interception-tools}/bin/intercept -g $DEVNODE | ${pkgs.interception-tools-plugins.caps2esc}/bin/caps2esc -m 0 | ${pkgs.interception-tools}/bin/uinput -d $DEVNODE"
        DEVICE:
          EVENTS:
            EV_KEY: [KEY_CAPSLOCK, KEY_ESC]
      - JOB: 
    '';
  };

  services.udev.packages = with pkgs; [ gnome-settings-daemon ];

  # List services that you want to enable:

  # Open ports in the firewall.
  networking.firewall.allowedTCPPorts = [ 3923 ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  networking.firewall.enable = true;
  # services.pipewire.wireplumber.enable = true;
  # Monitor network usage
  # services.vnstat.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?

  security = {
    polkit.enable = true;
  };
  xdg.portal = {
    xdgOpenUsePortal = true;
    enable = true;
    lxqt.enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-xapp
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      common = {
        default = [
          "xapp"
          "gtk"
        ];
      };
    };
  };
  xdg.mime.enable = true;
  xdg.mime.defaultApplications = {
    "application/octet-stream" = "cisco-pt8.desktop.desktop";
    "image/jpeg" = [ "org.nomacs.ImageLounge.desktop" ];
    "image/png" = [ "org.nomacs.ImageLounge.desktop" ];
    "video/mp4" = [ "mpv.desktop" ];
    "video/x-matroska" = [ "mpv.desktop" ]; # MKV
    "video/avi" = [ "mpv.desktop" ];
    "video/mpeg" = [ "mpv.desktop" ];
    "video/webm" = [ "mpv.desktop" ];
    "video/ogg" = [ "mpv.desktop" ];
    "application/pdf" = [ "org.pwmt.zathura-pdf-mupdf.desktop" ];
    "x-scheme-handler/http" = [ "zen-beta.desktop" ];
    "x-scheme-handler/https" = [ "zen-beta.desktop" ];
    "x-scheme-handler/magnet" = [ "transmission-gtk.desktop" ];
  };
  # Fix password prompt for nm-applet
  services.gnome.gnome-keyring.enable = true;
  # Workarround for GNS3 ubridge
  # security.wrappers.ubridge = {
  #   source = "${pkgs.ubridge}/bin/ubridge";
  #   capabilities = "cap_net_admin,cap_net_raw=ep";
  #   owner = "rizqirazkafi";
  #   group = "users";
  #   permissions = "u+rx,g+x";
  # };

}
