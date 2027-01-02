{ home, lib, ... }: let
email = "marley@marlstar.com";

# public keys trusted to sign commits; one per machine
signerKeys = [
	../../../keys/github-ssh-skultik.pub
	../../../keys/github-ssh-skultikpc.pub
];

line = file: ''${email} namespaces="git" ${lib.removeSuffix "\n" (builtins.readFile file)}'';
in home {
	home.file.".ssh/allowed_signers".text = lib.concatMapStringsSep "\n" line signerKeys + "\n";

	programs.git.settings.gpg.ssh.allowedSignersFile = "~/.ssh/allowed_signers";
}
