{ pkgs, ... }:

{
  imports = [
    ./common/fish.nix
    ./common/git.nix
    ./common/jujutsu.nix
    ./common/ghostty.nix
    ./common/neovim
    ./common/helix.nix
    ./common/claude-code.nix
    ./common/herdr.nix
    ./common/maki
    ./common/ssh.nix
  ];

  home.sessionVariables = {
    ERL_AFLAGS = "-kernel shell_history enabled";
  };

  home.packages = with pkgs; [
    # Tools
    coreutils
    dnsutils
    inetutils
    file
    fd
    fzf
    ripgrep
    ast-grep
    jq
    pv
    xh
    btop
    dust
    gnused
    (writeShellScriptBin "gsed" "exec ${gnused}/bin/sed \"$@\"") # macos gsed workaround
    ouch
    tealdeer
    # rainfrog
    difftastic
    wireguard-tools
    gnumake
    gh

    # AI 🤖
    ollama

    # Programming
    beam29Packages.erlang
    beam29Packages.rebar3
    beam29Packages.elixir_1_20
    # dotnetCorePackages.dotnet_9.sdk
    # mono
    nodejs_26
    corepack
    typescript
    luaPackages.fennel
    gcc
    gleam
    libiconv
    llvm
    python314
    uv
    rustup
    tailwindcss
    typst
    uiua
    # d2
    chez
    janet
    jpm
    ghc

    # LSPs and formatters
    biome
    dockerfile-language-server
    erlang-language-platform
    erlfmt
    beam28Packages.expert
    fennel-ls
    fnlfmt
    gdtoolkit_4
    haskell-language-server
    janet-format
    mdx-language-server
    nixd
    nixfmt
    nixpkgs-lint-community
    astro-language-server
    bash-language-server
    shellcheck
    tailwindcss-language-server
    typescript-language-server
    svelte-language-server
    phpactor
    prettierd
    pyright
    ruff
    ty
    rustywind
    shfmt
    stylua
    superhtml
    sql-formatter
    taplo
    tombi
    tinymist
    tree-sitter
    typstyle
    # omnisharp-roslyn
    vscode-langservers-extracted
    yaml-language-server
    (writeShellScriptBin "php-debug-adapter" ''
      node ${pkgs.vscode-extensions.xdebug.php-debug}/share/vscode/extensions/xdebug.php-debug/out/phpDebug.js
    '')
    # akkuPackages.scheme-langserver

    # fonts
    # ibm-plex
    # jetbrains-mono
    agave
    atkinson-hyperlegible
    cascadia-code
    commit-mono
    corefonts
    creep
    departure-mono
    fantasque-sans-mono
    fira-code
    hasklig
    inter
    julia-mono
    miracode
    nerd-fonts.symbols-only
    noto-fonts
    noto-fonts-color-emoji
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    recursive
    scientifica
    uiua386
    vista-fonts
    wqy_microhei
  ];

  programs = {
    zoxide.enable = true;

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    bat = {
      enable = true;
      config = {
        theme = "ansi";
        style = "plain";
      };
      extraPackages = with pkgs.bat-extras; [
        batdiff
        batman
        batpipe
        batgrep
        batwatch
      ];
    };

    eza = {
      enable = true;
      icons = "auto";
      git = true;
      extraOptions = [ "--group-directories-first" ];
    };

    atuin = {
      enable = true;
      flags = [ "--disable-up-arrow" ];
    };

    delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        syntax-theme = "ansi";
        keep-plus-minus-markers = true;
        line-numbers = true;
      };
    };
  };
}
