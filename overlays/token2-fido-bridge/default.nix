{ inputs, lib, ... }:
final: prev: {
	token2-fido-bridge = final.callPackage ../../pkgs/token2-fido-bridge (lib.sourceArgs inputs.token2-fido-bridge);
}
