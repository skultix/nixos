{ config, lib, ... }: let
is-pc = config.networking.hostName == "skultikpc";
in lib.mkMerge [
	(lib.mkIf is-pc { # Binary cache served from the PC
		services.harmonia.cache = {
			enable = true;
			signKeyPaths = [ config.age.secrets."harmonia/private-key".path ];

			settings = {
				bind = "[::]:5000";
				priority = 10; # Lower = higher priority
				# Incompatible with resuming, disable if connection is flaky
				enable_compression = true;
			};
		};

		networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 5000 ];

		age.secrets."harmonia/private-key" = {
			rekeyFile = ../../secrets/harmonia/private-key.age;
			mode = "0400";
		};
	})
	(lib.mkIf (!is-pc) { # Use the PC's cache on other devices
		nix.settings = {
			# Tailscale MagicDNS only: port 5000 is only open on tailscale0, and
			# Tailscale connects directly over LAN when both are at home anyway.
			substituters = [ "http://skultikpc:5000" ];
			trusted-public-keys = [
				"MyMachines:jZlsbbjuVisaqjVQ/9snYoX0dHzA/4NCXFTMg5/uQgk="
			];
			# Don't hang for ages when the PC is off or unreachable
			connect-timeout = 5;
		};
	})
]
