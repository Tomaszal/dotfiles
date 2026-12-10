{den, ...}: {
  den.hosts.x86_64-linux.work.users.tomaszal = {
    userName = "Tomaszal";
  };

  den.aspects.work = {
    nixos = {pkgs, ...}: {
      hardware.facter.reportPath = ./facter.json;
      boot.kernelPackages = pkgs.linuxPackages_latest;
      services.fwupd.enable = true;
    };

    provides.to-users.includes = with den.aspects; [
      dev
      dev.docker
      dev.postman
      dev.agents
      dev.webstorm

      collaboration

      programs.figma
      programs.oneleet

      system.middle-button-scroll.fenrir
      system.tailscale
    ];
  };
}
