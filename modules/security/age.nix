{ inputs, pkgs, lib, config, ... }: let
readKey = path: lib.removeSuffix "\n" (builtins.readFile path);

identityPaths = [
	"/etc/agenix/key.txt"
	# TEMPORARY: remove once all secrets are rekeyed to post-quantum recipients
	"/etc/ssh/ssh_host_ed25519_key"
];

masterIdentities = [
	{
		# quoted string, not a path literal, so the private key is never copied to the store
		identity = "/home/skultix/.config/age/key.txt";
		pubkey = readKey ../../keys/skultix.pub;
	}
];

backupKeys = [
	(readKey ../../keys/backup.pub)
];

agenix-rekey-package = inputs.agenix-rekey.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
	imports = [
		# inputs.agenix.nixosModules.default
		inputs.ragenix.nixosModules.default
		inputs.agenix-rekey.nixosModules.default
	];

	environment.systemPackages = with pkgs; [
		rage
		agenix-rekey-package
	];

	age.identityPaths = identityPaths;

	age.rekey = {
		hostPubkey = readKey (../../keys + "/${config.networking.hostName}.pub");
		masterIdentities = masterIdentities;
		extraEncryptionPubkeys = backupKeys;
		storageMode = "local";
		localStorageDir = ../.. + "/secrets/rekeyed/${config.networking.hostName}";
	};
}
