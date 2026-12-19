{ ... }:
{
  imports = [ ];

  programs.fish.functions = {
    evim = {
      description = "Run vim commands headlessly from input on stdin";
      body = # fish
        ''
          nvim -Es +$argv +'%print'
        '';
    };
  };
}
