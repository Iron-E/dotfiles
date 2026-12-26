{ lib, ... }:
{
  imports = [ ];

  fonts.fontconfig.configFile.rendering = {
    enable = lib.mkForce true;
    settings = {
      match = {
        "@target" = "font";
        edit = [
          {
            "@mode" = "assign";
            "@name" = "antialias";
            bool = "true";
          }
          {
            "@mode" = "assign";
            "@name" = "hinting";
            bool = "true";
          }
          {
            "@mode" = "assign";
            "@name" = "hintstyle";
            const = "hintfull";
          }
          {
            "@mode" = "assign";
            "@name" = "lcdfilter";
            const = "lcddefault";
          }
        ];
      };
    };
  };
}
