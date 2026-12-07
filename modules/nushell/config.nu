# Allow nonfree packages with nix run --impure
$env.NIXPKGS_ALLOW_UNFREE = "1"

# Make tree show colored output
$env.CLICOLOR = 1

alias , = comma

# Convert images to JPEG
def jpg [filename: path] {
  let output = $filename | path parse | update extension 'jpg' | path join
  magick $filename $output
}

$env.config.show_banner = false
$env.config.table.mode = "thin"
