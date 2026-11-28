# Apps needing system-level support (daemon, setuid helper, polkit rule),
# so they cannot just be home-manager packages.
{ ... }:

{
  programs.firefox.enable = true;

  # The GUI needs polkit to authorise unlocking; browser integration needs
  # the browser on an allowlist.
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
