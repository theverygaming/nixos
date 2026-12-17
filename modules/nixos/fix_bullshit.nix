{
  config,
  lib,
  ...
}:

{
  # fix infinite loop on older kernels
  # due to https://github.com/NixOS/nixpkgs/commit/c025c931eb6247e1937f89c437bfa5a50cb981ae combined with
  # the ExecCondition (https://github.com/systemd/systemd/issues/43963) that prevents systemd-coredumpd.service from starting.
  # it then keeps restarting and the system won't come up due to the sysinit.target wantedBy...
  # fucking bullshit. Also I couldn't find a NixOS issue for this and idk why :(
  config = lib.mkIf ((lib.toInt (lib.versions.minor config.boot.kernelPackages.kernel.version)) < 19) {
    systemd.services.systemd-coredumpd.wantedBy = lib.warn "still need the hacky bullshit fix :(" (lib.mkForce []);
  };
}
