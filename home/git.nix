{
  programs = {
    git = {
      enable = true;
      settings.user = {
        name = "H. Blanqueto";
        email = "mc4w6wmkrv@privaterelay.appleid.com";
      };
    };

    # Also registers gh as the git credential helper for github.com.
    gh.enable = true;

    ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "*" = {
          ForwardAgent = false;
          AddKeysToAgent = "no";
          Compression = false;
          ServerAliveInterval = 0;
          ServerAliveCountMax = 3;
          HashKnownHosts = false;
          UserKnownHostsFile = "~/.ssh/known_hosts";
          ControlMaster = "no";
          ControlPath = "~/.ssh/master-%r@%n:%p";
          ControlPersist = "no";
        };
        "github.com" = {
          User = "git";
          IdentityFile = "~/.ssh/id_ed25519_github";
          IdentitiesOnly = true;
        };
      };
    };
  };
}
