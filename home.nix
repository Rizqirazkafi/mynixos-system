{
  config,
  pkgs,
  pkgs-unstable,
  lib,
  nixgl,
  inputs,
  ...
}:

{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "rizqirazkafi";
  home.homeDirectory = "/home/rizqirazkafi";
  imports = [
    #list of inputs
    ./features/alacritty.nix
  ];

  stylix.targets = {
    neovim.enable = true;
    # neovim.transparentBackground.main = true;
    rofi.enable = true;
    qt.enable = false;
  };
  xdg.enable = true;
  # programs.alacritty.enable = true;
  programs.mpv = {
    enable = true;
    bindings = {
      "l" = "seek 10";
      "h" = "seek -10";
      "k" = "add volume 10";
      "j" = "add volume -10";
    };
    config = {
      mute = true;
    };
  };
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = [ "zen-beta.desktop" ];
      "image/jpeg" = [ "org.nomacs.ImageLounge.desktop" ];
      "image/png" = [ "org.nomacs.ImageLounge.desktop" ];
      "video/mp4" = [ "mpv.desktop" ];
      "video/x-matroska" = [ "mpv.desktop" ]; # MKV
      "video/avi" = [ "mpv.desktop" ];
      "video/mpeg" = [ "mpv.desktop" ];
      "video/webm" = [ "mpv.desktop" ];
      "video/ogg" = [ "mpv.desktop" ];
      "application/pdf" = [ "org.pwmt.zathura-pdf-mupdf.desktop" ];
      "default-web-browser" = [ "zen-beta.desktop" ];
      "x-scheme-handler/http" = [ "zen-beta.desktop" ];
      "x-scheme-handler/https" = [ "zen-beta.desktop" ];
      "x-scheme-handler/unknown" = [ "zen-beta.desktop" ];
      "x-scheme-handler/magnet" = [ "transmission-gtk.desktop" ];
    };
  };
  xdg.configFile."flatpak/overrides/global" = {
    text = ''
      [Context]
      filesystems=/home/rizqirazkafi/.themes/adw-gtk3:ro;xdg-config/MangoHud:ro;

      [Environment]
      GTK_THEME=adw-gtk3
    '';
    force = true;
  };

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.05"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    # list of packages
    hello
    lazygit
    tree
    nixpkgs-fmt
    # papirus-icon-theme
    # papirus-folders
    yarn
    pkgs-unstable.typst
    typescript-language-server
    typstyle
    pkgs-unstable.tinymist
    nodejs
    live-server
  ];

  home.file = {
    ".xprofile".text = ''
      xrandr --output eDP-1-1 --mode 1920x1080 --rate 60;
      xrandr --output eDP-1 --mode 1920x1080 --rate 60;
    '';
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    XDG_DATA_DIRS = "$XDG_DATA_DIRS:/usr/share:/var/lib/flatpak/exports/share:$HOME/.local/share/flatpak/exports/share";
    CHROME_EXECUTABLE = "google-chrome-stable";
    GSK_RENDERER = "cairo";
    JAVA_HOME = "${pkgs.jdk21}";
    # __GLX_VENDOR_LIBRARY_NAME = "mesa";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.bash = {
    enable = true;
    shellAliases = {
      ll = "ls -la";
      fanauto = "sudo nbfc set -f 0 -a; sleep 5 && sudo nbfc set -f 1 -a";
      fanhalf = "sudo nbfc set -f 0 -s 50; sleep 5 && sudo nbfc set -f 1 -s 50";
      fanmax = "sudo nbfc set -f 0 -s 100; sleep 6 && sudo nbfc set -f 1 -s 100";
      lg = "lazygit";
    };
    enableCompletion = true;
    bashrcExtra = ''
      export LS_COLORS+=":ow=01;33";
    '';
  };
  programs.neovim =
    let
      stdenv.hostPlatform.system = "x86_64-linux";
    in
    {
      withPython3 = true;
      enable = true;

      package = pkgs.neovim-unwrapped;
      extraPackages = with pkgs; [
        # nodejs_18
        xclip
        luajitPackages.lua-lsp
        luajitPackages.jsregexp
        luajitPackages.fidget-nvim
        luajitPackages.luasnip
        nil
        emmet-language-server
        stylua
        tree-sitter
        nixfmt
        ccls
        clang-tools
        fd
        vscode-langservers-extracted
        php
        intelephense
        asm-lsp
      ];

      plugins = with pkgs.vimPlugins; [
        lspkind-nvim
        vim-tmux-navigator
        lazygit-nvim
        plenary-nvim
        nvim-lspconfig
        {
          plugin = wrapping-nvim;
          config = "require('wrapping').setup()";
          type = "lua";
        }
        {
          plugin = indent-blankline-nvim;
          config = builtins.readFile ./nvim/plugin/ibl.lua;
          type = "lua";
        }
        {
          plugin = dressing-nvim;
          # config = "require('dressing').enable({})";
          # type = "lua";
        }
        # {
        #   plugin = CopilotChat-nvim;
        #   config =  ''vim.lsp.config("CopilotChat").setup()'';
        #   type = "lua";
        # }
        # { plugin = copilot-vim; }
        {
          plugin = nvim-lspconfig;
          config = builtins.readFile ./nvim/plugin/lsp.lua;
          type = "lua";
        }
        {
          plugin = flutter-tools-nvim;
          config = builtins.readFile ./nvim/plugin/flutter-tools.lua;
          type = "lua";
        }
        neodev-nvim
        {
          plugin = nvim-cmp;
          config = builtins.readFile ./nvim/plugin/cmp.lua;
          type = "lua";
        }
        {
          plugin = autoclose-nvim;
          config = "require('autoclose').setup()";
          type = "lua";
        }
        {
          plugin = telescope-nvim;
          config = builtins.readFile ./nvim/plugin/telescope.lua;
          type = "lua";
        }
        {
          plugin = harpoon;
          config = builtins.readFile ./nvim/plugin/harpoon.lua;
          type = "lua";
        }
        {
          plugin = fidget-nvim;
          config = builtins.readFile ./nvim/plugin/fidget.lua;
          type = "lua";
        }
        {
          plugin = which-key-nvim;
          config = builtins.readFile ./nvim/plugin/which-key.lua;
          type = "lua";
        }
        telescope-fzf-native-nvim
        # if luasnip broken, use this:
        # https://github.com/nvim-lua/kickstart.nvim/issues/537
        luasnip

        # inputs.nixpkgs-legacy.legacyPackages.${pkgs.system}.vimPlugins.luasnip

        cmp-buffer
        cmp-nvim-lsp
        cmp_luasnip
        # cmp-snippy
        friendly-snippets
        # inputs.nixpkgs-legacy.legacyPackages.${pkgs.system}.vimPlugins.friendly-snippets
        vim-snipmate
        cmp-latex-symbols
        ncm2
        ncm2-path
        ncm2-bufword
        ncm2-html-subscope
        vim-latex-live-preview
        {
          plugin = gitsigns-nvim;
          config = builtins.readFile ./nvim/plugin/gitsigns.lua;
          type = "lua";
        }
        {
          plugin = none-ls-nvim;
          config = builtins.readFile ./nvim/plugin/none-ls-nvim.lua;
          type = "lua";
        }
        {
          plugin = lualine-nvim;
          config = builtins.readFile ./nvim/plugin/lualine.lua;
          type = "lua";
        }
        markdown-preview-nvim
        typst-preview-nvim
        {
          plugin = (
            nvim-treesitter.withPlugins (p: [
              p.tree-sitter-nix
              p.tree-sitter-bash
              p.tree-sitter-json
              p.tree-sitter-latex
              p.tree-sitter-typst
              p.tree-sitter-vimdoc
              p.tree-sitter-javascript
              p.tree-sitter-markdown
              p.tree-sitter-html
              p.tree-sitter-css
              # p.tree-sitter-arduino
              p.tree-sitter-dart
              p.tree-sitter-php
              p.tree-sitter-c
              p.tree-sitter-cpp
              p.tree-sitter-gas # GNU Assembler
            ])
          );
          config = builtins.readFile ./nvim/plugin/treesitter.lua;
          type = "lua";

        }
        vim-nix
        ansible-vim
      ];

      initLua = "	${builtins.readFile ./nvim/options.lua}\n";

    };
  home.file = {
    ".config/nvim/after" = {
      source = ./nvim/after;
      recursive = true;
    };
    ".config/picom" = {
      source = ./picom;
      recursive = true;
    };
  };

  xsession = {
    enable = true;
  };
  fonts.fontconfig.enable = true;
  # programs.alacritty = { enable = true; };
  programs.rofi = {
    enable = true;
  };
  programs.vicinae = {
    enable = true;
    systemd.enable = true;
    systemd.autoStart = true;
    settings = {
      close_on_focus_loss = true;
      consider_preedit = true;
    };
  };
  # gtk = {
  #   enable = true;
  #   font.name = "TerminessNerdFont-Regular";
  #   font.package = pkgs.terminus_font;
  #   font.size = 14;
  # };
  #
  # qt = {
  #   enable = true;
  #   style.name = "kvantum";
  #   platformTheme.name = "kvantum";
  #   style.catppuccin = { enable = true; };
  # };

  # catppuccin = {
  #   enable = true;
  #   flavor = "mocha";
  #   accent = "lavender";
  #   nvim = {
  #     enable = true;
  #     flavor = "mocha";
  #   };
  #   rofi = {
  #     enable = true;
  #     flavor = "mocha";
  #   };
  #   kvantum = {
  #     enable = true;
  #     apply = true;
  #     flavor = "mocha";
  #     accent = "lavender";
  #   };
  #   gtk = {
  #     enable = true;
  #     flavor = "mocha";
  #     icon.enable = true;
  #     icon.flavor = "mocha";
  #     icon.accent = "lavender";
  #   };
  # };

}
