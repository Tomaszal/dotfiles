{
  den.aspects.system.emulation.nixos.boot.binfmt = {
    emulatedSystems = ["aarch64-linux"];
    addEmulatedSystemsToNixSandbox = false;
  };
}
