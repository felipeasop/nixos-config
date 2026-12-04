# Entrada: árvore do comando (`shfmt --to-json`); $cwd e $scratch via --arg.
# Saída: decisão do hook PreToolUse, ou nada quando o comando não usa curl/wget.

def net: [ "curl", "wget" ];
def wrappers: [ "command", "env", "exec", "nice", "nohup", "stdbuf", "time", "timeout", "watch", "xargs", "parallel", "find", "flock", "unbuffer" ];
def interpreters: [ "sh", "bash", "zsh", "fish", "dash", "ksh", "mksh", "busybox", "perl", "ruby", "node", "deno", "bun", "php", "lua", "tclsh", "sudo", "doas", "run0", "pkexec", "su", "eval", "source", ".", "xargs", "exec", "env", "nix-shell", "nix" ];
def extractors: [ "tar", "bsdtar", "unzip", "cpio", "7z", "unrar" ];

def in($xs): . as $x | $xs | any(.[]; . == $x);
def base: if . == null then null else split("/") | last end;

# Palavra estática vira texto; com $VAR ou $(…) vira null.
def wstr:
  [ .Parts[]?
    | if .Type == "Lit" or .Type == "SglQuoted" then .Value
      elif .Type == "DblQuoted" then
        [ .Parts[]? | if .Type == "Lit" then .Value else null end ]
        | if any(.[]; . == null) then null else join("") end
      else null end ]
  | if any(.[]; . == null) then null else join("") end;

def args: [ .Args[]? | wstr ];
def stmts: [ .. | objects | select((.Cmd | type) == "object" and .Cmd.Type == "CallExpr") ];
def cmdname: .Cmd | args | .[0] | base;
def is_net: cmdname | in(net);
def has_net: any(stmts[]; is_net);

def cwd_known($root): ($root | stmts | any(.[]; cmdname | in([ "cd", "pushd", "popd" ]))) | not;

# Caminho dentro de /tmp/claude-<uid>, ou saída padrão.
def safe($cwdok):
  if . == null then false
  elif in([ "-", "/dev/null", "/dev/stdout", "/dev/stderr" ]) then true
  else
    (if startswith("/") then .
     elif startswith("~") then null
     elif $cwdok then $cwd + "/" + .
     else null end)
    | . != null
      and (split("/") | any(.[]; . == "..") | not)
      and (. == $scratch or startswith($scratch + "/"))
  end;

# Separa opções: [{k, v}]. $short: letras curtas que levam valor; $long: longas que levam valor.
def parse($short; $long):
  . as $a
  | reduce range(1; $a | length) as $i ({ skip: false, out: [] };
      if .skip then .skip = false
      else
        $a[$i] as $t
        | if $t == null then .out += [ { k: "?", v: null } ]
          elif ($t | startswith("--")) and ($t | length) > 2 then
            ($t | index("=")) as $eq
            | if $eq != null then .out += [ { k: $t[0:$eq], v: $t[($eq + 1):] } ]
              elif ($t | in($long)) then .out += [ { k: $t, v: $a[$i + 1] } ] | .skip = true
              else .out += [ { k: $t, v: null } ] end
          elif ($t | startswith("-")) and ($t | length) > 1 then
            ($t[1:] | split("")) as $cs
            | ([ range(0; $cs | length) as $j | select($cs[$j] | in($short | split(""))) | $j ] | .[0]) as $j
            | if $j == null then .out += [ $cs[] | { k: ("-" + .), v: null } ]
              else
                $t[($j + 2):] as $rest
                | .out += [ $cs[0:$j][] | { k: ("-" + .), v: null } ]
                | .out += [ { k: ("-" + $cs[$j]), v: (if $rest == "" then $a[$i + 1] else $rest end) } ]
                | .skip = ($rest == "")
              end
          else . end
      end)
  | .out;

def opt($ks): [ .[] | select(.k | in($ks)) ];
def method_sends: any(.[]; .v == null or (.v | ascii_upcase | in([ "GET", "HEAD" ]) | not));

def curl_reasons($cwdok):
  parse("AbcCdDeEFHKmoPQrtTuUwxXYyz";
    [ "--data", "--data-ascii", "--data-binary", "--data-raw", "--data-urlencode", "--form", "--form-string",
      "--upload-file", "--json", "--request", "--config", "--unix-socket", "--abstract-unix-socket", "--output",
      "--dump-header", "--cookie-jar", "--trace", "--trace-ascii", "--stderr", "--libcurl", "--etag-save",
      "--hsts", "--alt-svc", "--output-dir", "--write-out", "--header", "--user-agent", "--cookie", "--max-time",
      "--connect-timeout", "--retry", "--proxy", "--user", "--referer", "--range", "--cacert", "--cert", "--key",
      "--resolve", "--connect-to", "--url" ])
  | . as $o
  | (($o | opt([ "--output-dir" ]) | .[0].v) // null) as $dir
  | [ (if any($o[]; .k == "?") then "argumento dinâmico ($VAR ou $(…))" else empty end),
      (if ($o | opt([ "-d", "--data", "--data-ascii", "--data-binary", "--data-raw", "--data-urlencode", "-F", "--form",
                      "--form-string", "-T", "--upload-file", "--json" ]) | length) > 0
          or ($o | opt([ "-X", "--request" ]) | method_sends)
       then "envia dados" else empty end),
      (if ($o | opt([ "-K", "--config", "--unix-socket", "--abstract-unix-socket" ]) | length) > 0
       then "config externa ou socket local" else empty end),
      (if any($o[]; .k | in([ "-w", "--write-out" ])) and any($o[]; (.v // "") | contains("%output{"))
       then "--write-out grava arquivo" else empty end),
      ($o | opt([ "-o", "--output", "-D", "--dump-header", "-c", "--cookie-jar", "--trace", "--trace-ascii", "--stderr",
                  "--libcurl", "--etag-save", "--hsts", "--alt-svc", "--output-dir" ])[]
        | select(.v | safe($cwdok) | not) | "grava \(.v // "?") fora de \($scratch)"),
      (if ($o | opt([ "-O", "--remote-name", "--remote-name-all", "-J", "--remote-header-name" ]) | length) > 0
          and (($dir // ".") | safe($cwdok) | not)
       then "-O grava na pasta atual, fora de \($scratch)" else empty end) ];

def wget_reasons($cwdok):
  parse("aABDeiIloOPQRtTUwX";
    [ "--output-document", "--output-file", "--append-output", "--directory-prefix", "--post-data", "--post-file",
      "--body-data", "--body-file", "--method", "--execute", "--config", "--save-cookies", "--load-cookies",
      "--warc-file", "--rejected-log", "--hsts-file", "--user-agent", "--header", "--tries", "--timeout", "--wait",
      "--input-file", "--base", "--domains", "--level", "--accept", "--reject", "--user", "--password" ])
  | . as $o
  | (($o | opt([ "-P", "--directory-prefix" ]) | .[0].v) // ".") as $dir
  | [ (if any($o[]; .k == "?") then "argumento dinâmico ($VAR ou $(…))" else empty end),
      (if ($o | opt([ "--post-data", "--post-file", "--body-data", "--body-file" ]) | length) > 0
          or ($o | opt([ "--method" ]) | method_sends)
       then "envia dados" else empty end),
      (if ($o | opt([ "-e", "--execute", "--config" ]) | length) > 0 then "config externa" else empty end),
      ($o | opt([ "-O", "--output-document", "-o", "--output-file", "-a", "--append-output", "--save-cookies",
                  "--warc-file", "--rejected-log", "--hsts-file", "-P", "--directory-prefix" ])[]
        | select(.v | safe($cwdok) | not) | "grava \(.v // "?") fora de \($scratch)"),
      (if (($o | opt([ "-O", "--output-document" ]) | length) == 0 or any($o[]; .k | in([ "-b", "--background" ])))
          and ($dir | safe($cwdok) | not)
       then "grava na pasta atual, fora de \($scratch)" else empty end) ];

# O que recebe a saída do download num pipe.
def pipe_reasons($cwdok):
  [ .. | objects | select(.Type == "BinaryCmd" and (.Op | in([ "|", "|&" ])) and (.X | has_net))
    | .Y | stmts[]
    | (.Cmd | args) as $a
    | ($a[0] | base) as $b
    | (if $b == null then "pipe para comando dinâmico"
       elif ($b | in(interpreters)) or ($b | test("^python[0-9.]*$")) then "saída do download vai para \($b)"
       elif $b == "tee" then
         ($a[1:][] | select(startswith("-") | not) | select(safe($cwdok) | not) | "tee grava \(.) fora de \($scratch)")
       elif $b | in(extractors) then
         ([ range(1; $a | length) as $i | select($a[$i] | in([ "-C", "--directory" ])) | $a[$i + 1] ] | .[0] // ".") as $d
         | if $d | safe($cwdok) then empty else "\($b) extrai fora de \($scratch)" end
       else empty end),
      (.Redirs[]? | select(.Op | in([ ">", ">>", "&>", "&>>", ">|" ])) | .Word | wstr
        | select(safe($cwdok) | not) | "redireciona para \(. // "?") fora de \($scratch)") ];

. as $root
| cwd_known($root) as $cwdok
| ($root | stmts | map(select(is_net))) as $calls
| [ ($calls[]
      | (.Cmd | args) as $a
      | (if ($a[0] | base) == "curl" then $a | curl_reasons($cwdok) else $a | wget_reasons($cwdok) end)[],
        (.Redirs[]? | select(.Op | in([ ">", ">>", "&>", "&>>", ">|" ])) | .Word | wstr
          | select(safe($cwdok) | not) | "redireciona para \(. // "?") fora de \($scratch)")),
    ($root | pipe_reasons($cwdok)[]),
    ($root | .. | objects | select(.Type == "CmdSubst" or .Type == "ProcSubst") | select(has_net)
      | "download dentro de $(…) ou <(…)"),
    ($root | stmts[] | (.Cmd | args) as $a | ($a[0] | base) as $b
      | if ($b | in(wrappers)) and any($a[1:][]; base | in(net)) then "curl/wget chamado por \($b)"
        elif ($b | in(interpreters)) and any($a[1:][]; . != null and test("\\b(curl|wget)\\b")) then "curl/wget dentro de \($b) -c"
        else empty end) ]
| unique as $reasons
| if ($calls | length) == 0 and ($reasons | length) == 0 then empty
  elif ($reasons | length) == 0 then
    { hookSpecificOutput: { hookEventName: "PreToolUse", permissionDecision: "allow",
        permissionDecisionReason: "curl/wget só lê: saída na tela ou em \($scratch)" } }
  else
    { hookSpecificOutput: { hookEventName: "PreToolUse", permissionDecision: "ask",
        permissionDecisionReason: "curl/wget: \($reasons | join("; "))" } }
  end
