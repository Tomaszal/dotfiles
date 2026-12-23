{inputs, ...}: {
  flake-file.inputs.keys.url = "github:tomaszal/keys";

  den.aspects.tomaszal.homeManager.programs.git.signing.key = "${inputs.keys.ssh.yubikey.unattended}";
}
