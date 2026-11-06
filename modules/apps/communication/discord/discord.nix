{ home, inputs, pkgs, ... }: home {
	imports = [ inputs.nixcord.homeModules.nixcord ];

	programs.nixcord = {
		enable = true;

		discord = {
			equicord.enable = true;
			openASAR.enable = true;
			krisp.enable = true;
			commandLineArgs = [
				"--enable-features=VaapiVideoDecoder,MiddleClickAutoscroll"
				"--ozone-platform-hint=auto"
			];
			settings = {
				SKIP_HOST_UPDATE = true;
				SKIP_MODULE_UPDATE = true;
				openasar.setup = true;
			};
		};

		config = {
			enabledThemes = [ "system24.css" ];

			frameless = true;
		};
	};

	# config.themes.<name> doesn't work lol
	xdg.configFile."Equicord/themes/system24.css".source = "${inputs.discord-system24}/build/system24.css";

	stylix.targets.nixcord.enable = false;

	xdg.autostart.entries = [
		"${pkgs.discord}/share/applications/discord.desktop"
	];

	programs.niri.settings.window-rules = [
		{ # Always open on comms workspace & maximised
			matches = [ { app-id = "discord"; } ];
			open-on-workspace = "communication";
			open-maximized = true;
		}
		{ # Don't focus when autostarting at launch
			matches = [ { app-id = "discord"; at-startup = true; } ];
			open-focused = false;
		}
	];
}
