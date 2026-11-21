self: super: {
  gleam = super.stdenvNoCC.mkDerivation rec {
    name = "gleam";
    version = "v1.18.1";
    # version = "nightly";
    src = super.fetchurl (
      if super.stdenv.hostPlatform.isDarwin then
        {
          url = "https://github.com/gleam-lang/gleam/releases/download/${version}/gleam-${version}-aarch64-apple-darwin.tar.gz";
          sha256 = "sha256-Gq4h/VxwuJ4JckJ5NKE7M4hu+n8Iv0KOG67l69ENF1M=";
        }
      else
        {
          url = "https://github.com/gleam-lang/gleam/releases/download/${version}/gleam-${version}-x86_64-unknown-linux-musl.tar.gz";
          sha256 = "sha256-SVWjjC6MmUV0WOJHFHLM1e48Rb12N6MVzjO8zw3XXZ4=";
        }
    );
    phases = [ "installPhase" ];
    installPhase = ''
      mkdir -p $out/bin
      tar -xvf $src -C $out/bin
      chmod +x $out/bin/gleam
    '';
  };

  # spork/fmt formatter; spork isn't in nixpkgs
  janet-format =
    let
      spork = super.fetchFromGitHub {
        owner = "janet-lang";
        repo = "spork";
        rev = "v1.3.0";
        sha256 = "sha256-H6QdzMXesedPmyGzq83H9rDxyw61Efv8BOPP+2rmulg=";
      };
    in
    super.writeShellScriptBin "janet-format" ''
      JANET_PATH=${spork} exec ${super.janet}/bin/janet ${spork}/bin/janet-format "$@"
    '';

  # Vim Plugins
  vimPlugins = super.vimPlugins // rec {
    vclib-nvim = super.vimUtils.buildVimPlugin {
      pname = "vclib-nvim";
      version = "2026-11-30";
      src = super.fetchFromGitHub {
        owner = "algmyr";
        repo = "vclib.nvim";
        rev = "c83945c63dc0c5c8687ba0eff5a40af1f8bf6002";
        sha256 = "sha256-LhaWlULVoCjJ9Qi4xSJFJqU/yBbQ8R1EoMUt0t2BPSs=";
      };
    };
    vcmarkers-nvim = super.vimUtils.buildVimPlugin {
      dependencies = [ vclib-nvim ];
      pname = "vcmarkers-nvim";
      version = "2026-11-30";
      src = super.fetchFromGitHub {
        owner = "algmyr";
        repo = "vcmarkers.nvim";
        rev = "c83f72c422473bb430d09280d8bd7c0aa903df1a";
        sha256 = "sha256-heUK7J9dVjZvkgQ+s7Ae0fXeDy5CLvHumhwhXLhov7o=";
      };
    };
    everforest-nvim = super.vimUtils.buildVimPlugin {
      pname = "everforest-nvim";
      version = "2026-11-30";
      src = super.fetchFromGitHub {
        owner = "neanias";
        repo = "everforest-nvim";
        rev = "a0e9edc57379e8feafc6ba207c26dbb12fc1b6d8";
        sha256 = "sha256-+/GahVEA2ensvI/EWCH/tRVbCYUxAKPXmyzZEra8u40=";
      };
    };
    uiua-vim = super.vimUtils.buildVimPlugin {
      pname = "uiua-vim";
      version = "2026-11-30";
      src = super.fetchFromGitHub {
        owner = "Apeiros-46B";
        repo = "uiua.vim";
        rev = "5071e4a22fd2952617ae995cd3fab737c77753ae";
        sha256 = "sha256-ppTyUS1MZbmZavluI61SsnbzyMrZNEpjVpPrunFFK84=";
      };
    };
    mdx-nvim = super.vimUtils.buildVimPlugin {
      pname = "mdx-nvim";
      nvimSkipModules = [ "minimal-init" ];
      version = "2026-11-30";
      src = super.fetchFromGitHub {
        owner = "davidmh";
        repo = "mdx.nvim";
        rev = "6c3dc7c4a4b58b5d86404c21a9b4655282ca08c5";
        sha256 = "sha256-gkEz2fGQxZkqrJwVyB1LW8d6Z3BUR+nm4e7qX5D3Ak4=";
      };
    };
  };
}
