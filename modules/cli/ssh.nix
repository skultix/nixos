{ home, ... }: home {
	programs.ssh = {
		enable = true;
		enableDefaultConfig = false;
		settings = {
			"*" = {
				# forwardAgent = true;
				addKeysToAgent = "yes";
				userKnownHostsFile = "~/.ssh/known_hosts";
				controlMaster = "no";
				controlPath = "~/.ssh/master-%r@%n:%p";
				controlPersist = "no";
			};

			"github.com" = {
				# NIST P-384 until github supports MLDSA hybrid
				identityFile = "~/.ssh/id_ecdsa384_github";
				identitiesOnly = true;
			};
		};
	};

	services.ssh-agent.enable = true;
}
