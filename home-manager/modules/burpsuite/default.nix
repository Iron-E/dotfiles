{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    mkPackageOption
    ;

  cfg = config.programs.burpsuite;
in
{
  options.programs.burpsuite = {
    enable = mkEnableOption "burpsuite";
    package = mkPackageOption pkgs "burpsuite" { nullable = true; };
  };

  config = mkIf (cfg.enable && pkgs.stdenv.hostPlatform.isLinux) {
    home.packages = mkIf (cfg.package != null) [
      (
        let
          fonts =
            pkgs.writeText "burp-fonts.conf" # xml
              ''
                <?xml version="1.0"?>
                <!DOCTYPE fontconfig SYSTEM "fonts.dtd">
                <fontconfig>
                  <!-- fontconfig's own default rules, from the store, not /etc -->
                  <include ignore_missing="yes">${pkgs.fontconfig.out}/etc/fonts/conf.d</include>
                  <!-- everything HM generates: font dirs, default-fonts, rendering -->
                  <include ignore_missing="yes">${config.xdg.configHome}/fontconfig/conf.d</include>
                </fontconfig>
              '';
        in
        pkgs.writeShellScriptBin "burpsuite" ''
          wayland=0
          if [ -n "''${WAYLAND_DISPLAY:-}" ]; then
            case "$WAYLAND_DISPLAY" in
              /*) sock=$WAYLAND_DISPLAY ;;
              *)  sock=''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/$WAYLAND_DISPLAY ;;
            esac

            [ -S "$sock" ] && wayland=1
          fi

          if [ "$wayland" = 1 ]; then
            export JDK_JAVA_OPTIONS="-Dsun.java2d.xrender=false -Dsun.java2d.uiScale=1 -Dsun.java2d.dpiaware=true"
            export FONTCONFIG_FILE=${fonts}
          fi

          exec ${lib.getExe cfg.package} "$@"
        ''
      )
    ];
  };
}
