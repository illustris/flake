{ stdenv, lib, src, version, php, ... }:
with lib;
stdenv.mkDerivation rec {
	pname = "pinephone-keyboard";
	inherit src version;

	buildInputs = [ php ];

	installPhase = ''
		mkdir -p $out/bin
		find build -type f -executable | xargs -I{} cp {} $out/bin
	'';
	meta = {
		platforms = [ "aarch64-linux" ];
	};
}
