let carapace_completer = {|place|
  carapace $place.command.0 nushell ...$place.command | from json
}

let zoxide_completer = {|place|
  $place.command | skip 1 | zoxide query -l ...$in | lines | where {|x| $x != $env.PWD}
}

let nh_completer = {|place|
  COMPLETE=nu ^nh -- ...($place.command | skip 1) | from json
}

let external_completer = {|place|
  match $place.command.0 {
    nh => $nh_completer
    z | zi | __zoxide_z | __zoxide_zi => $zoxide_completer
    _ => $carapace_completer
  } | do $in $place
}

$env.config.completions.external = {
  enable: true
  completer: $external_completer
}
