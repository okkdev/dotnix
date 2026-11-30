{ inputs, pkgs, ... }:
let
  # not in nixpkgs
  semble = pkgs.writeShellScriptBin "semble" ''
    exec ${pkgs.uv}/bin/uvx semble@0.7.3 "$@"
  '';

  ast-grep-mcp = pkgs.writeShellApplication {
    name = "ast-grep-mcp";
    runtimeInputs = with pkgs; [
      ast-grep
      jq
    ];
    text = "exec ${pkgs.runtimeShell} ${./ast-grep-mcp.sh}";
  };

  maki-claude = pkgs.fetchFromGitHub {
    owner = "bzzimmy";
    repo = "maki-claude";
    rev = "679fd1b9cdb608f1f99c82733ce0504a62b80e7d"; # 2026-11-18
    hash = "sha256-u1nYEzg/r8hlqFwhLzTDO/iRVJl45EfxkN8I6DslimQ=";
  };

  lancet = pkgs.fetchzip rec {
    version = "v0.4.3";
    url = "https://github.com/TannerMidd/LANCET-model/releases/download/${version}/lancet-${version}-nano-cpu-int8.zip";
    hash = "sha256-iQS0hGuScz6MpwyPzuLRB6hRsb5cTtbyiegDF/Jw9m8=";
  };

  lancet-classify = pkgs.writeShellApplication {
    name = "lancet-classify";
    runtimeInputs = [
      (pkgs.python3.withPackages (ps: [
        ps.numpy
        ps.tokenizers
        ps.onnxruntime
      ]))
    ];
    text = ''
      export OPENBLAS_NUM_THREADS=1
      printf '%s\n' "$1" | python3 -I ${lancet}/classify.py --model ${lancet}/model
    '';
  };

  maki = inputs.maki.packages.${pkgs.stdenv.hostPlatform.system}.default;

  maki-wrapped = pkgs.writeShellApplication {
    name = "maki";

    runtimeInputs = [
      maki
      pkgs.bubblewrap
      pkgs.git
      pkgs.openssl # maki-claude login
    ];

    text = ''
      MAKI_ARGS=()
      EXTRA_MOUNTS=()
      MOUNT_PATHS=()

      while [[ $# -gt 0 ]]; do
        case "$1" in
          --mount)
            EXTRA_MOUNTS+=(--ro-bind "''${2%/}" "''${2%/}")
            MOUNT_PATHS+=("''${2%/}")
            shift 2
            ;;
          *) MAKI_ARGS+=("$1"); shift ;;
        esac
      done

      RO_PATHS=(
        /usr
        /bin
        /lib
        /lib64
        /nix
        /etc/nix
        /etc/profiles
        /etc/static/profiles
        /run/current-system
        /etc/resolv.conf
        /etc/hosts
        /etc/passwd
        /etc/group
        /etc/ssl/certs/ca-bundle.crt
        /etc/ssl/certs/ca-certificates.crt
        /etc/localtime
        "$HOME/.config/git"
        "$HOME/.config/jj"
        "$HOME/.rustup"
        "$HOME/.cargo"
        "$HOME/.mix"
      )

      RO_BINDS=()
      for path in "''${RO_PATHS[@]}"; do
        RO_BINDS+=(--ro-bind-try "$path" "$path")
      done

      # maki state + uv/huggingface caches for semble
      RW_DIRS=(
        "$HOME/.config/maki"
        "$HOME/.local/state/maki"
        "$HOME/.local/share/maki"
        "$HOME/.local/logs/maki"
        "$HOME/.cache/maki"
        "$HOME/.cache/uv"
        "$HOME/.local/share/uv"
        "$HOME/.cache/huggingface"
      )

      RW_BINDS=()
      for dir in "''${RW_DIRS[@]}"; do
        mkdir -p "$dir"
        RW_BINDS+=(--bind "$dir" "$dir")
      done

      hide_gitignored() {
        local dir="$1"
        if git -C "$dir" rev-parse --git-dir > /dev/null 2>&1; then
          while IFS= read -r file; do
            [[ "$file" =~ ^\.maki(/|$) ]] && continue
            [[ "$file" =~ (^|/)(AGENTS(\.local)?|CLAUDE)\.md$ ]] && continue
            [[ "$file" =~ (^|/)(node_modules|vendor|build|target|\.venv|\.jj)(/|$) ]] && continue
            if [[ -L "$dir/$file" ]]; then
              continue
            elif [[ -d "$dir/$file" ]]; then
              HIDE_BINDS+=(--tmpfs "$dir/$file")
            elif [[ -f "$dir/$file" ]]; then
              HIDE_BINDS+=(--ro-bind /dev/null "$dir/$file")
            fi
          done < <(git -C "$dir" ls-files --ignored --exclude-standard --others --directory)
        fi
      }

      HIDE_BINDS=()
      hide_gitignored "$PWD"
      for mpath in "''${MOUNT_PATHS[@]}"; do
        hide_gitignored "$mpath"
      done

      exec bwrap \
        "''${RO_BINDS[@]}" \
        --bind "$PWD" "$PWD" \
        "''${RW_BINDS[@]}" \
        --setenv HOME "$HOME" \
        --setenv USER "$USER" \
        --setenv PATH "$PATH" \
        --setenv SSL_CERT_FILE /etc/ssl/certs/ca-bundle.crt \
        --tmpfs /tmp \
        --proc /proc \
        --dev /dev \
        --share-net \
        --unshare-pid \
        --die-with-parent \
        --chdir "$PWD" \
        "''${EXTRA_MOUNTS[@]}" \
        "''${HIDE_BINDS[@]}" \
        maki "''${MAKI_ARGS[@]}"
    '';
  };
in
{
  home.packages = [
    (if pkgs.stdenv.hostPlatform.isDarwin then maki else maki-wrapped)
    semble
    lancet-classify
  ];

  xdg.configFile = {
    "maki" = {
      source = ./config;
      recursive = true;
    };

    # read-only: /mcp toggles won't persist
    "maki/mcp.toml".text = ''
      [mcp.ast-grep]
      command = ["${ast-grep-mcp}/bin/ast-grep-mcp"]
    '';
  };

  # Packages
  xdg.dataFile."maki/site/pack/nix/start/maki-claude".source = maki-claude;
}
