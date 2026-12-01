{ pkgs, ... }:

let
  commonShellConfig = ''
    alias ll="ls -lah"
    alias ..="cd .."
    alias ...="cd ../.."
    alias gst="git status"
    alias glog="git log --oneline"
    alias gco="git checkout"
    alias dc="docker compose"
    alias di="docker images"
    alias dps="docker ps"
    alias json="jq ."
    alias yaml="yq ."

    mkcd() {
      mkdir -p "$@" && cd "$_"
    }

  '';
in
{
  home.packages = [
    pkgs.carapace
    (pkgs.runCommand "den-zsh-completions" { } ''
      dest="$out/share/zsh/site-functions"
      mkdir -p "$dest"
      for tool in go node direnv claude; do
        ${pkgs.carapace}/bin/carapace "$tool" zsh > "$dest/_den_$tool"
      done
      ${pkgs.uv}/bin/uvx --generate-shell-completion zsh > "$dest/_uvx"
      ${pkgs.livekit-cli}/bin/lk completion zsh > "$dest/_lk"
    '')
  ];

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$python$nodejs$golang$terraform$docker_context$cmd_duration$line_break$character";
      directory = {
        truncation_length = 3;
        style = "blue";
      };
      git_branch = {
        format = " [$branch]($style)";
        style = "purple";
      };
      git_status = {
        format = "([$all_status$ahead_behind]($style))";
        style = "red";
      };
      cmd_duration = {
        min_time = 2000;
        format = " [$duration]($style)";
      };
      character = {
        success_symbol = "[❯](green)";
        error_symbol = "[❯](red)";
      };
      package.disabled = true;
    };
  };

  programs.zsh = {
    enable = true;
    initContent = commonShellConfig + ''
      # Load gh's function before wrapping it. Its autoload file registers itself.
      source ${pkgs.github-cli}/share/zsh/site-functions/_gh
    '' + builtins.readFile ../scripts/completions.zsh + builtins.readFile ../scripts/greeting.zsh;
    syntaxHighlighting.enable = true;
    history = {
      size = 10000;
      save = 10000;
      extended = true;
      share = true;
      ignoreDups = true;
      ignoreSpace = true;
    };
    localVariables.KEYTIMEOUT = "1";
  };
}
