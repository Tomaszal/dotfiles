{
  den.default.nixos = {
    networking.networkmanager.enable = true;

    # Prevent facter from enabling per-interface dhcpcd alongside NetworkManager.
    hardware.facter.detected.dhcp.enable = false;
  };
}
