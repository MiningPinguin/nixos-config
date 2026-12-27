# d-mk4 secrets: decrypted at activation from age-encrypted files in the repo.
{ pkgs, user, ... }:
{
  # Kept in the home directory so clones and reinstalls do not carry it.
  age.identityPaths = [ "/home/${user}/.config/age/keys.txt" ];

  age.secrets.openrouter-api-key = {
    file = ../../secrets/openrouter-api-key.age;
    owner = user;
    mode = "0400";
  };

  home-manager.users.${user}.home.packages = [
    pkgs.age
    pkgs.ragenix
    (pkgs.writeShellScriptBin "edit-secret" ''
      exec ${pkgs.ragenix}/bin/ragenix \
        --rules /home/${user}/nixos-config/secrets/secrets.nix \
        --identity /home/${user}/.config/age/keys.txt \
        --edit "$@"
    '')
  ];
}
