# d-mk4 network: the NIC has to be re-armed on every boot, after a power cut too.
{
  networking.interfaces.eno1.wakeOnLan.enable = true;

  # Shell and the model tunnel come in over the tailnet, never the LAN.
  services.openssh = {
    enable = true;
    openFirewall = false;
  };
  # 22 for SSH and the model tunnel, 3389 for KRdp (docs/desktop.md).
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 22 3389 ];
}
