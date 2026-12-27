{ home, inputs, ... }: {
	imports = [ inputs.umbriel.nixosModules.default ];

	programs.umbriel.enable = true;

	nix.settings = {
		extra-substituters = [ "https://noctalia.cachix.org" ];
		extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
	};
} // home {
	imports = [ inputs.umbriel.homeModules.default ];

	programs.umbriel = {
		# enable = true;
		# settings = {};
	};
}
