# The shared desktop: X, audio, Bluetooth, Flatpak and the graphical apps.
#
# services.xserver.enable also turns hardware.graphics on, via nixpkgs'
# mkDefault in services.graphical-desktop. Nothing here sets it, and nothing
# should have to. docs/architecture.md says what depends on it and what to
# check if it stops being true.
{
  pkgs,
  user,
  ...
}:
{
  # Discord 1.0.171 needs build_info.json's module root; docs/desktop.md says why and when to drop this.
  nixpkgs.overlays = [
    (final: prev: {
      discord = prev.discord.override {
        unwrappedDiscord = prev.discord.passthru.unwrappedDiscord.overrideAttrs (old: {
          nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.jq ];
          postInstall = ''
            for app in $out/opt/*/; do
              jq --arg root "''${app}modules" \
                '. + { disableUpdater: true, localModulesRoot: $root }' \
                "$app/resources/build_info.json" > build_info.json
              install -m444 build_info.json "$app/resources/build_info.json"
            done
          '' + (old.postInstall or "");
        });
      };
    })
  ];

  services.xserver = {
    enable = true;
    xkb.layout = "us";
    wacom.enable = true;
  };

  boot.plymouth.enable = true;

  # Printing
  services.printing.enable = true;

  # Audio
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa = {
      enable = true;
      support32Bit = true;
    };
    pulse.enable = true;
  };

  # Bluetooth: pulls in bluez, so bluetoothctl and btmon are around too
  hardware.bluetooth.enable = true;

  # Wi-Fi
  networking.networkmanager.wifi.backend = "iwd";

  environment.systemPackages = with pkgs; [
    # Remote desktop, file dialogs and media playback
    gvfs
    remmina
    yad

    # CJK fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];

  # Proprietary and user-facing applications.
  home-manager.users.${user}.home.packages = with pkgs; [
    discord
    firefox
    google-chrome
    jellyfin-desktop
    spotify
  ];
}
