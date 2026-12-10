{
  den.default = {
    nixos = {
      pkgs,
      mv,
      ...
    }: {
      environment.systemPackages = [mv.fast.latest.mission-center];

      users.groups.mission-center = {};

      services.udev.extraRules = ''
        SUBSYSTEM=="powercap", ATTR{name}=="package-*", TEST=="energy_uj", \
          RUN+="${pkgs.coreutils}/bin/chgrp mission-center /sys%p/energy_uj", \
          RUN+="${pkgs.coreutils}/bin/chmod 0440 /sys%p/energy_uj"
      '';

      security.wrappers.nethogs = {
        source = "${pkgs.nethogs}/bin/nethogs";
        owner = "root";
        group = "mission-center";
        permissions = "0750";
        capabilities = "cap_net_admin,cap_net_raw,cap_dac_read_search,cap_sys_ptrace+ep";
      };
    };

    user.extraGroups = ["mission-center"];

    homeManager.dconf.settings."io/missioncenter/MissionCenter".first-time-running = false;
  };
}
