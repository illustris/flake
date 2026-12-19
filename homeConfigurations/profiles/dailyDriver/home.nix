{...}@inputs:
{ pkgs, ... }: {
	home = {
		homeDirectory = "/home/illustris";
		packages = with pkgs.illustris; [ vpnpass fzpass ];
		stateVersion = "23.05";
		username = "illustris";
	};
	imports = [
		../../modules/bash
		../../modules/chromium
		../../modules/claude-code
		../../modules/dailyDriverUtils
		(import ../../modules/emacs inputs)
		(import ../../modules/firefox inputs)
		# (import ../../modules/mangowc inputs)
		../../modules/git
		../../modules/gpg-agent
		../../modules/hyprland
		../../modules/pass
		../../modules/serverUtils
	];
}
