{ python3Packages, src, version, ... }:

python3Packages.buildPythonPackage {
	pname = "proxmove";
	inherit src version;
	# These dirs confuse setuptools for some reason
	patchPhase = "rm -rf artwork assets";
	propagatedBuildInputs = with python3Packages; [
		proxmoxer
	];
	pyproject = true;
	build-system = with python3Packages; [ setuptools ];
}
