{
  networking = {
    hostName = "ThinkPad-L14-Gen2";
    networkmanager.enable = true;
  };

  systemd.services.NetworkManager-wait-online.enable = false;

  programs.ssh.askPassword = "";

  # Printer discovery.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };
}
