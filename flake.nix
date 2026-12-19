{
	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
		home-manager = {
			url = "github:nix-community/home-manager";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		bend-mode = {
			url = "github:davidawad/bend-mode.el";
			flake = false;
		};
		firefox-addons = {
			url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		dwm = {
			url = "github:illustris/dwm/dev";
			flake = false;
		};
		st = {
			url = "github:illustris/st";
			flake = false;
		};
		hyprland-workspace-layouts = {
			url = "github:zakk4223/hyprworkspacelayouts";
			flake = false;
		};
		perf-map-agent = {
			url = "github:jvm-profiling-tools/perf-map-agent";
			flake = false;
		};
		pinephoneKeyboard = {
			url = "git+https://xff.cz/git/pinephone-keyboard";
			flake = false;
		};
		proxmove = {
			url = "github:ossobv/proxmove";
			flake = false;
		};
		token2-fido-bridge = {
			url = "github:token2/token2-fido-bridge";
			flake = false;
		};
		vhd2vl = {
			url = "github:ldoolitt/vhd2vl";
			flake = false;
		};
		# mango = {
		# 	url = "github:DreamMaoMao/mangowc";
		# 	inputs.nixpkgs.follows = "nixpkgs";
		# };
	};

	outputs = { self, nixpkgs, home-manager, ... }: with nixpkgs.lib; with self.lib; let
		pkgsForSystem = system: import nixpkgs {
			inherit system;
			overlays = with self.overlays; [ lib pkgs suckless ];
		};
	in {
		lib = import ./lib {inherit (nixpkgs) lib;};
		packages = genAttrs [
			"x86_64-linux"
			"aarch64-linux"
			"riscv64-linux"
		] (system: let
			pkgs = pkgsForSystem system;
		in {
			inherit (pkgs) dwm st;
		} // (import ./pkgs {
			inherit pkgs system;
			inherit (self) inputs;
		}));

		nixosModules = import ./modules {
			lib = nixpkgs.lib // self.lib;
			inherit self;
		};

		homeManagerModules.hyprland = ./homeConfigurations/modules/hyprland;
		checks = genAttrs [ "x86_64-linux" "aarch64-linux" ] (system: let
			pkgs = pkgsForSystem system;
		in {
			hyprlock-shm = pkgs.hyprlock.tests.shmPool;
			hyprland = pkgs.runCommand "hyprland-controller-tests" {
				nativeBuildInputs = [ pkgs.lua pkgs.python3 ];
			} (indent ''
				export XDG_RUNTIME_DIR="$TMPDIR/runtime" HYPRLAND_INSTANCE_SIGNATURE=test
				mkdir -p "$XDG_RUNTIME_DIR"
				lua ${./homeConfigurations/modules/hyprland}/test.lua
				PYTHONDONTWRITEBYTECODE=1 python ${./homeConfigurations/modules/hyprland}/test_panel.py
				touch "$out"
			'');
		});

		overlays = genAttrs (dirs ./overlays) (name:
			import ./overlays/${name} self
		);

		devShells = genAttrs [ "x86_64-linux" ] (system: let
			pkgs = pkgsForSystem system;
		in {
			fpga = pkgs.mkShell {
				packages = with self.packages.${system}; with pkgs; [
					oss-cad-suite-bin vhd2vl
					yosys
					nextpnrWithGui
					icestorm
					dfu-util
				];
			};
			ctf = pkgs.mkShell {
				shellHook = indent ''
					export PS1='>'$PS1
					export _JAVA_AWT_WM_NONREPARENTING=1
				'';
				packages = with pkgs; with python3Packages; [
					bintools-unwrapped
					ghidra
					pwntools
					radare2
					ropper
				];
			};
		});

		homeConfigurations = genAttrs (dirs ./homeConfigurations/profiles) (name:
			import ./homeConfigurations/profiles/${name} self
		);

		templates = genAttrs (dirs ./templates) ( name: {
			description = name;
			path = ./templates/${name};
		});

		bundlers = genAttrs [
			"x86_64-linux"
			"aarch64-linux"
			"riscv64-linux"
		] (system: let
			pkgs = pkgsForSystem system;
		in import ./bundlers { inherit pkgs; });
	};
}
