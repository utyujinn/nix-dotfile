{ config, pkgs, lib, inputs, home-manager, ...}:{
  
  nixpkgs.config.allowUnfree = true;
  system.stateVersion = "25.11";
  wsl.enable = true;
  wsl.defaultUser = "unia";

  home-manager = {
    users.unia = import ./wsl-home.nix;
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-bak";
    extraSpecialArgs = { inherit inputs; };
  };

  users.users.unia = {
    shell = pkgs.zsh;
  };

  programs = {
    zsh.enable=true;
	  nix-ld.enable = true;
  };
	
	virtualisation.podman = {
    enable = true;
    defaultNetwork.settings.dns_enabled = true;
  };

	services.tailscale.enable = true;
	services.cloudflared = {
  enable = true;
  tunnels = {
    "oxicloud" = {
      credentialsFile = "/etc/cloudflared/oxicloud.json";
      default = "http_status:404";
      ingress = {
        "talk.utyujin.com"  = "http://localhost:8000";
      };
    };
  };
};

	environment.systemPackages = with pkgs; [
    # Development
    python3
    uv
    gcc
    git
		cloudflared
    claude-code

    # Text Editors
		vim
    neovim
    emacs

    # Terminal Tools
    wget
    yazi
    zsh
    zsh-autosuggestions
    dbus
    rclone
    zoxide
    tree
    gh
    atuin

	];

  fonts = {
    packages = with pkgs; [
      udev-gothic
      source-han-serif
      source-han-sans
      (pkgs.stdenv.mkDerivation {
        name = "Kosefont JP";
        src = pkgs.fetchFromGitHub {
          owner = "lxgw";
          repo = "kose-font";
          rev = "v3.123";
          sha256 = "sha256-WDVMsdU9ZWWl0txziT70lbS0gGde+aCl5TBZ4OhEjHg=";
        };
        installPhase = ''
          install -d -m755 $out/share/fonts/truetype
          find . -name "*.ttf" -exec install -m644 {} $out/share/fonts/truetype/ \;
        '';
      })
    ];
    fontconfig = {
      defaultFonts = {
        serif     = [ "Source Han Serif" "Kosefont JP" ];
        sansSerif = [ "Source Han Sans"  "Kosefont JP" ];
        monospace = [ "UDEV Gothic" ];
      };
    };
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
	systemd.services."sysinit-reactivation".serviceConfig.TimeoutSec = 10;
}
