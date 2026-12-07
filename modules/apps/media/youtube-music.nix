{ home, pkgs, inputs, ... }: let
ytm-rs = inputs.ytm-rs.packages.${pkgs.stdenv.hostPlatform.system}.default;
in home {
	home.packages = with pkgs; [
		# pear-desktop
		ytm-rs
	];

	xdg.autostart.entries = [
		# "${pkgs.pear-desktop}/share/applications/${(builtins.elemAt pkgs.pear-desktop.desktopItems 0).name}"
		"${ytm-rs}/share/applications/ytm-rs.desktop"
	];
}
