{ inputs, ... }:
final: prev: {
	dwm = prev.dwm.overrideAttrs { src = inputs.dwm; };
	st = prev.st.overrideAttrs { src = inputs.st; };
}
