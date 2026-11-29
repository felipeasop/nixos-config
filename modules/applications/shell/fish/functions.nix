{
  den.aspects.fish = {
    homeManager = {
      programs.fish = {
        functions = {
          history = ''
            if contains -- "$argv[1]" delete merge clear clear-session save append
                builtin history $argv
            else
                builtin history --show-time='%F %T ' $argv
            end
          '';

          # backup arq [arq...] → arq.bak; pergunta antes de sobrescrever.
          backup = ''
            for f in $argv
                cp -ai -- $f $f.bak
            end
          '';

          # !! e !$ do bash, pelo `abbr --function` do FAQ do fish.
          __last_command = ''
            set -q history[1]; or return 1
            printf '%s\n' $history[1]
          '';
          __last_argument = ''
            set -q history[1]; or return 1
            set -l tokens (commandline --input=$history[1] --tokens-expanded)
            string escape -- $tokens[-1]
          '';
        };

        shellAbbrs = {
          "!!" = {
            position = "anywhere";
            function = "__last_command";
          };
          "!$" = {
            name = "'!$'";
            position = "anywhere";
            function = "__last_argument";
          };
        };
      };
    };
  };
}
