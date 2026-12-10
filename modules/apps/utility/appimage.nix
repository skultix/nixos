{ pkgs, lib, ... }:
let
	# AppImages export LD_LIBRARY_PATH pointing at their bundled libs, which
	# leaks into the browser when they open links (e.g. Discord login) and makes
	# it crash. This xdg-open strips that before handing off to the real one.
	clean-xdg-open = pkgs.writeShellScriptBin "xdg-open" ''
		unset LD_LIBRARY_PATH LD_PRELOAD APPDIR APPIMAGE
		exec ${pkgs.xdg-utils}/bin/xdg-open "$@"
	'';
in {
	programs.appimage = {
		enable = true;
		binfmt = true;
		package = pkgs.appimage-run.override {
			extraPkgs = pkgs: [
				(lib.hiPrio clean-xdg-open) # shadows /usr/bin/xdg-open in the sandbox
			];
		};
	};
}
