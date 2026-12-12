{ home, pkgs, lib, config, inputs, ... }: let
minecraft = config.cfg.games.minecraft;
in {
	options = {
		cfg.games.minecraft = {
			enable = lib.mkOption {
				default = true;
			};
			
			clients = {
				lunar.enable = lib.mkEnableOption "enable Lunar Client";
				oneclient.enable = lib.mkEnableOption "enable OneClient/OneLauncher";
				modrinth = {
					enable = lib.mkOption { default = true; };
					useNative = lib.mkOption { default = false; }; # use flatpak instead
				};
			};

			cubelify.enable = lib.mkOption {
				default = true;
			};
		};
	};

	config = lib.mkIf minecraft.enable ({
		# For hosting servers
		networking.firewall = {
			allowedTCPPorts = [ 25565 25575 ]; # Java
			allowedUDPPortRanges = [{ from=19132; to=19132; }]; # Bedrock
		};
	}
	// home {
		programs.prismlauncher = {
			enable = true;
			package = (pkgs.prismlauncher.override {
				additionalLibs = with pkgs; [
					wayland
					libxkbcommon
					libdecor
					dbus
					gtk3
				];
				additionalPrograms = with pkgs; [ ffmpeg ];
				jdks = with pkgs; [
					graalvmPackages.graalvm-ce
					temurin-bin-8
					zulu17
					zulu
					zulu25
				];
			});
		};

		home.packages = with pkgs; []
		++ lib.optional minecraft.clients.lunar.enable lunar-client
		++ lib.optional (minecraft.clients.modrinth.enable && minecraft.clients.modrinth.useNative) modrinth-app
		++ lib.optional minecraft.clients.oneclient.enable inputs.oneclient.packages.${pkgs.stdenv.hostPlatform.system}.default
		++ lib.optional minecraft.cubelify.enable cubelify
		;

		services.flatpak.packages = lib.mkIf (minecraft.clients.modrinth.enable && !minecraft.clients.modrinth.useNative) [
			"com.modrinth.ModrinthApp"
		];

		# single instance dbus claim so login links don't just open a different window
		services.flatpak.overrides = lib.mkIf (minecraft.clients.modrinth.enable && !minecraft.clients.modrinth.useNative) {
			"com.modrinth.ModrinthApp"."Session Bus Policy"."org.ModrinthApp.SingleInstance" = "own";
		};

		programs.niri.settings.window-rules = [{
			matches = [{
				app-id = "[Mm]inecraft.*";
				is-floating = true;
			}];
			opacity = 0.5;
		}];
	});
}
