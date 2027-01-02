{ home, pkgs, ... }: {
	# enable system-wide because nixos needs it
	programs.git = {
		enable = true;
		package = pkgs.gitFull;
	};
}
// home {
	programs.git = {
		enable = true;
		package = pkgs.gitFull;
		settings = {
			user = {
				name = "Marley Reeves";
				email = "marley@marlstar.com";
			};
			init = {
				defaultBranch = "main";
			};
			branch = {
				autoSetupMerge = true;
			};
			push = {
				autoSetupRemote = true;
			};
			fetch = {
				prune = true;
			};
			pull = {
				rebase = "merges";
			};
			merge = {
				conflictStyle = "zdiff3";
			};
			rebase = {
				autoStash = true;
				rerere = true;
			};
			url = {
				"git@github.com:".insteadOf = "gh:";
				"git@gitlab.com:".insteadOf = "glab:";
				"git@github.com:Marleys-Uni-Work/".insteadOf = "uni:";
			};
			alias = {
				lg = "log --graph --pretty=format:'%Cred%h%d %Cgreen%ar %Cblue[%an]  %Creset%s'";
			};
		};
		signing = {
			signByDefault = true;
			format = "ssh";
			key = "~/.ssh/id_ecdsa384_github.pub";
		};
		maintenance.enable = true;
	};
}
