{ ... }:
{
  imports = [ ];

  programs.fish = {
    functions.__aws_complete = {
      description = "Completion for aws-cli";
      body = # fish
        ''
          set --local --export COMP_SHELL fish
          set --local --export COMP_LINE (commandline -pc)

          if string match -q -- - (commandline -pt)
              set COMP_LINE "$COMP_LINE-"
          end

          aws_completer | command sed 's/ $//'
        '';
    };

    completions.aws = # fish
      ''
        # See: github.com/aws/aws-cli/issues/1079
        complete --command aws --no-files --arguments '(__aws_complete)'
      '';
  };
}
