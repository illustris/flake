{...}@inputs:
{ pkgs, ... }: {
	imports = [
		../../modules/bash
		(import ../../modules/emacs inputs)
		../../modules/git
		../../modules/gpg-agent
	];
}
