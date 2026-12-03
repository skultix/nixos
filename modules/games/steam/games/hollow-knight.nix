{ inputs, pkgs, ... }: {
	environment.systemPackages = with pkgs; [
		# TODO: fix aspid
		# inputs.aspid.packages.${pkgs.stdenv.hostPlatform.system}.default
		lumafly
	];
}
