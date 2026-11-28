# Applications that need system-level support -- a daemon, a setuid helper, or
# a polkit rule -- so they can't just be a home-manager package.
{ ... }:

{
  programs.firefox.enable = true;

  # CLI `op` plus the GUI. The GUI needs polkit to authorise unlocking, and
  # browser integration needs the browser on an allowlist.
  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "mtroque" ];
  };

  environment.etc."1password/custom_allowed_browsers" = {
    text = ".firefox-wrapped\nfirefox\n";
    mode = "0755";
  };
}
