{ ... }:
{
  imports = [ ];

  wayland.windowManager.sway.systemd = {
    enable = true;
    dbusImplementation = "broker";
  };

  wayland.windowManager.sway.extraSessionCommands = # sh
    ''
      export QT_WAYLAND_DISABLE_WINDOWDECORATION="1"

      # Fix for some Java AWT applications (e.g. Android Studio),
      # use this if they aren't displayed properly:
      export _JAVA_AWT_WM_NONREPARENTING=1
    '';
}
