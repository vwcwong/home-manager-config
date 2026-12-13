{ pkgs, ... }:
let
  nc = "${pkgs.netcat}/bin/nc";
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    matchBlocks = {
      desktop = {
        user = "vincent";
        serverAliveInterval = 30;
        serverAliveCountMax = 3;
        controlMaster = "auto";
        controlPath = "~/.ssh/cm-%r@%h:%p";
        controlPersist = "10m";
        # Asks the desk-waker board (github.com/vwongdev/desk-waker) to wake the
        # desktop, then waits up to 30s for SSH before connecting.
        proxyCommand = "sh -c '"
          + "echo -n wake | ${nc} -u -w1 desk-waker 9 >/dev/null; "
          + "for i in $(seq 30); do ${nc} -z -w1 %h %p && break; sleep 1; done; "
          + "exec ${nc} %h %p'";
      };

      "*" = {
        extraOptions.IPQoS = "none";
      };
    };
  };
}
