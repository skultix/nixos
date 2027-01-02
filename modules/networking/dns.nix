{ lib, config, ... }: let
default-nameservers = [ "8.8.8.8" "4.4.4.4" ];
dns = config.cfg.networking.dns;
in {
	options = {
		cfg.networking.dns = {
			nameservers = lib.mkOption {
				type = lib.types.listOf lib.types.str;
				default = default-nameservers;
			};

			nextdns.enable = lib.mkOption {
				type = lib.types.bool;
				default = true;
			};
		};
	};

	config = lib.mkMerge [
		# Standard
		{
			networking = {
				nameservers = dns.nameservers;
				dhcpcd.extraConfig = "nohook resolv.conf";
				networkmanager.dns = "systemd-resolved";
			};

			services.resolved.enable = true;
		}

		# NextDNS
		(lib.mkIf dns.nextdns.enable {
			age.secrets.nextdns = {
				rekeyFile = ../../secrets/networking/nextdns.age;
				path = "/etc/systemd/resolved.conf.d/nextdns.conf";
				owner = "systemd-resolve";
			};

			systemd.services.systemd-resolved.restartTriggers = [
				config.age.secrets.nextdns.rekeyFile
			];
		})
	];
}
