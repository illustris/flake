{ stdenv, lib, src, version, cmake, jdk, flamegraph, makeWrapper, ... }:
with lib;
stdenv.mkDerivation rec {
	name = "perf-map-agent";
	inherit src version;

	nativeBuildInputs = [ cmake makeWrapper ];
	propagatedBuildInputs = [ jdk ];

	preFixup = ''
		for n in $(find $out/bin -type f -executable); do
			wrapProgram "$n" \
				--set-default JAVA_HOME ${jdk.home} \
				--set-default FLAMEGRAPH_DIR ${flamegraph}/bin
		done
	'';

	installPhase = indent ''
		rm ../bin/create-links-in
		mkdir -p $out
		mv ../bin out $out/
	'';

	meta = {
		description = "A java agent to generate /tmp/perf-<pid>.map files for JIT-compiled methods for use with perf tools";
		homepage = "https://github.com/jvm-profiling-tools/perf-map-agent";
		license = licenses.gpl2;
		maintainers = with maintainers; [ illustris ];
		platforms = [ "x86_64-linux" "aarch64-linux" ];
	};
}
