{ users, ... }:

{
  home.username = users.crow.name;
  home.homeDirectory = users.crow.homeDirectory;
  home.stateVersion = "26.05";

  imports = [
    ./applications.nix
    ./cli.nix
    ./develop.nix
    ./git
    ./home-manager.nix
    ./nixvim
    ./onepassword.nix
    ./ssh.nix
    ./theme.nix
  ];

  programs.home-manager.enable = true;

  programs.zsh = {
    enable = true;
    shellAliases = {
      ls = "ls --color=auto";
      grep = "grep --color=auto";
      egrep = "grep -E --color=auto";
      fgrep = "grep -F --color=auto";
      diff = "diff --color=auto";
      ip = "ip -color=auto";
    };
    initContent = ''
      export PATH="$HOME/.local/bin:$PATH"

      export PNPM_HOME="$HOME/.local/share/pnpm"
      case ":$PATH:" in
        ":$PNPM_HOME/bin:"*) ;;
        *) export PATH="$PNPM_HOME/bin:$PATH" ;;
      esac

      export NVM_DIR="$HOME/.nvm"
      [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

      autoload -Uz vcs_info
      precmd() { vcs_info }
      setopt prompt_subst
      zstyle ':vcs_info:git:*' formats ' (%b)'
      zstyle ':vcs_info:git:*' actionformats ' (%b|%a)'
      PROMPT='%B%F{green}%n@%m%f%b %B%F{blue}%~%f%b%F{yellow}''${vcs_info_msg_0_}%f %# '
    '';
  };

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };
}
