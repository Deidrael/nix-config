{
  inputs,
  lib,
  ...
}:
{
  imports = lib.flatten [
    ./hardware-configuration.nix
    inputs.hardware.nixosModules.raspberry-pi-3
  ];

  # ========== Host Specification ==========
  hostSpec = {
    hostName = "apollo";
    role = {
      type = "server";
    };
    tailscale = {
      routingFeatures = "both";
    };
  };

  # Compressed in-memory swap; disk swap devices are disabled below
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 25;
  };

  # Daemon is enabled by default; slices are not
  systemd.oomd = {
    enableRootSlice = true;
    enableSystemSlice = true;
  };

  boot = {
    loader = {
      systemd-boot.enable = lib.mkDefault false;
      efi.canTouchEfiVariables = lib.mkDefault false;
      timeout = 3;
    };
    # Pi kernel has CONFIG_PSI_DEFAULT_DISABLED=y; oomd slices need psi enabled
    kernelParams = [ "psi=1" ];
  };

  swapDevices = [ ];

}
