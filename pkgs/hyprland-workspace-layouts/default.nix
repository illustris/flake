{
	lib,
	stdenv,
	src,
	version,
	hyprland,
	pkg-config,
	...
}:

stdenv.mkDerivation {
	pname = "hyprWorkspaceLayouts";
	inherit src version;

	patches = [
		./add-getlayout.patch
		./fix-null-window.patch
	];

	nativeBuildInputs = [
		pkg-config
	] ++ hyprland.nativeBuildInputs;

	buildInputs = hyprland.buildInputs ++ [
		hyprland.dev
	];

	# Disable meson configuration phase
	dontUseMesonConfigure = true;

	configurePhase = ''
		runHook preConfigure
		runHook postConfigure
	'';

	buildPhase = ''
		runHook preBuild
		make all
		runHook postBuild
	'';

	installPhase = ''
		runHook preInstall
		mkdir -p $out/lib
		cp workspaceLayoutPlugin.so $out/lib/libhyprWorkspaceLayouts.so
		runHook postInstall
	'';

	meta = with lib; {
		description = "Workspace-specific window layouts for Hyprland";
		homepage = "https://github.com/zakk4223/hyprworkspacelayouts";
		license = licenses.bsd3;
		platforms = platforms.linux;
	};
}
