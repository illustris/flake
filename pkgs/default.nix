{ pkgs, system, inputs, ... }:
with pkgs.lib;

filterAttrs (_: isDerivation) (genAttrs (dirs ./.) (name: (
	# replace drvs for unsupported archs with null
	let
		# Non-flake source inputs share their package directory's name.
		args = optionalAttrs (inputs ? ${name}) (sourceArgs inputs.${name});
		pkg = pkgs.callPackage (./. + "/${name}") args;
	in
	tern (elem system (attrByPath [ "meta" "platforms" ] [system] pkg)) pkg null
)))
