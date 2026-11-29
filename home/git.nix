{ pkgs, ... }:

{
  programs.git = {
    enable = true;
    settings = {
      user.name = "mtroque";
      user.email = "181335750+mtroque@users.noreply.github.com";
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;

      # Lets `git push` reuse the gh login instead of a PAT in a dotfile.
      credential."https://github.com".helper = "!${pkgs.gh}/bin/gh auth git-credential";
      credential."https://gist.github.com".helper = "!${pkgs.gh}/bin/gh auth git-credential";
    };
  };
}
