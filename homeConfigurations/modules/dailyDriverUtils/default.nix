{ pkgs, config, lib, ... }:

{
	home.packages = with pkgs; [
		flamegraph
		lazygit
		ncdu
		nix-diff
		nix-index
		nmap
		perlPackages.AppClusterSSH
		python3
		signal-desktop
		sysstat
		trilium-next-desktop
		illustris.ccssh
	];
}
