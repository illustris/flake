{ lib, stdenv, fetchFromGitHub, cmake, pkg-config, pcsclite }:

stdenv.mkDerivation {
	pname = "token2-fido-bridge";
	version = "0.1.4";

	src = fetchFromGitHub {
		owner = "token2";
		repo = "token2-fido-bridge";
		rev = "408cf5419d80047147103cd6de85c204f23d6557";
		hash = "sha256-1Csl1bU5vdzNFbJKEXfAG3BVGhaPbZBvdoGDQ477omc=";
	};

	patches = [ ./u2f-extended-apdu.patch ];

	nativeBuildInputs = [ cmake pkg-config ];
	buildInputs = [ pcsclite ];
	cmakeFlags = [ (lib.cmakeBool "STATIC_CXX_RUNTIME" false) ];

	doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
	checkPhase = ''
		runHook preCheck
		$CXX -std=c++17 -UNDEBUG -I../src $(pkg-config --cflags libpcsclite) \
			${./test-apdu.cpp} -o test-apdu
		./test-apdu
		runHook postCheck
	'';

	# NixOS supplies the systemd unit and loads uhid declaratively.
	installPhase = ''
		runHook preInstall
		install -Dm755 token2-fido-bridge "$out/bin/token2-fido-bridge"
		install -Dm644 "$src/packaging/70-token2-fido-bridge.rules" "$out/lib/udev/rules.d/70-token2-fido-bridge.rules"
		runHook postInstall
	'';

	meta = {
		description = "Bridge PC/SC smartcards to FIDO2 over virtual USB HID";
		homepage = "https://github.com/token2/token2-fido-bridge";
		license = lib.licenses.mit;
		mainProgram = "token2-fido-bridge";
		platforms = lib.platforms.linux;
	};
}
