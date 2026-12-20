{ pkgs, ... }:

{
	# Allow unfree packages
	nixpkgs.config.allowUnfree = true;

	environment.systemPackages = with pkgs; [
		# Apps
		vesktop fluxer-bin signal-desktop
		obsidian
		mpv # Media Player
		qalculate-gtk # Calculator
		kitty
		gimp
		zathura # PDF Reader
		# kdePackages.dolphin # File Manager
		# pavucontrol # Volume Control
		# foliate # E-Book Reader

		# Games
		prismlauncher # Minecraft
		tty-solitaire # freesweep tetris

		# CLI Tools
		fastfetch
		btop iotop
		eza # a modern replacement for ls
		jq # required for a bind to switch between floating and tiled windows in hyprland NOT ANYMORE
		brightnessctl
		playerctl
		wireplumber # audio control
		wl-clipboard # required for screenshots
		trash-cli # required for recycle-bin plugin for yazi
		nix-prefetch-github # utility to get the latest commit hash of a repo
		mediainfo # required for mediainfo plugin for yazi
		ffmpeg
		vivify # view markdown in a browser
		yt-dlp
		sops
		exiftool # show exif meta info in yazi opener
		gitui
		cloc # count lines of code
		clock-rs # a simple clock in a terminal
		# clipse # clipboard manager
		# wirelesstools # required for iwconfig to return wifi signal quicker
		# dragon-drop # drag and drop utility
		# wev # wayland event viewer
		# rmpc # music player
		# joecalsend # TUI Localsend
		# cdrkit # for genisoimage

		# DE/Rice
		hyprpaper hyprpicker # hyprpolkitagent # Hyprland utils
		hyprshot swappy # Screenshots
		# libnotify # for notify-send # Notifications
		elephant walker # App Launcher

		# Zed
		(zed-editor.fhsWithPackages(pkgs: with pkgs; [ roslyn-ls ]))
	];

	programs = {
		steam = {
			enable = true;
			package = pkgs.steamWithMillennium;
		};

		obs-studio = {
			enable = true;
			# enableVirtualCamera = true;
		};

		localsend.enable = true;

		ssh = {
			startAgent = true;
			extraConfig = "AddKeysToAgent yes";
		};

		zoxide.enable = true;

		hyprland = {
			enable = true;
			xwayland.enable = true;
			package = pkgs.hyprland;
		};

		hyprlock.enable = true;

		noctalia.enable = true;

		bat.enable = true;
	};

	services.hypridle.enable = true;
}
