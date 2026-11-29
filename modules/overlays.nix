# Packages that aren't in nixpkgs, or need a tweak on top of it.
{ ... }:

{
  nixpkgs.overlays = [
    (final: prev: {
      orca-ide = final.callPackage ../pkgs/orca-ide.nix { };

      # Antigravity's product.json declares `agy` as its CLI alias (the
      # equivalent of VS Code's `code`), but the nixpkgs package only installs
      # `antigravity`. Anything expecting the documented name -- Orca lists it
      # as an agent -- fails with "command not found" without this.
      antigravity = prev.antigravity.overrideAttrs (old: {
        postFixup = (old.postFixup or "") + ''
          ln -s antigravity "$out/bin/agy"
        '';
      });

      # Two fixes to the DMS keybind panel (Mod+K):
      #
      #  1. The key badge sets a width but never a wrapMode, and DMS's
      #     StyledText defaults to WordWrap -- so "Mod + Ctrl + Page_Down"
      #     renders over two lines instead of eliding. Force one line.
      #  2. Abbreviate the longest key names so they fit the badge rather
      #     than being cut off by that elide.
      #
      # --replace-fail means a DMS upgrade that touches these lines breaks the
      # build loudly instead of silently dropping the patch.
      # Patched in postInstall, not postPatch: the derivation copies the QML
      # straight out of $src rather than the unpacked tree, so a postPatch
      # edit never reaches the output.
      dms-shell = prev.dms-shell.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          substituteInPlace $out/share/quickshell/dms/Modals/KeybindsModal.qml \
            --replace-fail \
              'width: Math.min(keyText.implicitWidth + 12, 160)' \
              'width: Math.min(keyText.implicitWidth + 12, 230)' \
            --replace-fail \
              'width: Math.min(implicitWidth, 148)' \
              'width: Math.min(implicitWidth, 218); wrapMode: Text.NoWrap' \
            --replace-fail \
              'anchors.leftMargin: 170' \
              'anchors.leftMargin: 240' \
            --replace-fail \
              'Math.floor(width / 350)' \
              'Math.floor(width / 520)' \
            --replace-fail \
              'text: (modelData.key || "").replace(/\+/g, " + ")' \
              'text: (modelData.key || "").replace("Page_Down", "PgDn").replace("Page_Up", "PgUp").replace("WheelScrollDown", "WheelDn").replace("WheelScrollUp", "WheelUp").replace("WheelScrollRight", "WheelRt").replace("WheelScrollLeft", "WheelLt").replace(/\+/g, " + ")'
        '';
      });
    })
  ];
}
