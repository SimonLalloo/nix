# Custom scripts and their dependencies. The leading underscore keeps import-tree from loading this.
pkgs:
let
  # Formats files of various types.
  format = pkgs.writeShellScriptBin "format" ''
    set -euo pipefail
    usage() {
      echo "usage: format <file> [-o <output>]" >&2
      exit 1
    }
    [ "$#" -eq 1 ] || { [ "$#" -eq 3 ] && [ "$2" = "-o" ]; } || usage
    file="$1"
    out="''${3:-$file}"
    tmp="$(mktemp)"
    trap 'rm -f "$tmp"' EXIT
    case "$file" in
      *.json) jq . "$file" > "$tmp" ;;
      *.xml) xmllint --format "$file" > "$tmp" ;;
      *)
        echo "format: unsupported file type: $file" >&2
        exit 1
        ;;
    esac
    cat "$tmp" > "$out"
  '';
in
[
  format
  pkgs.jq # JSON formatting
  pkgs.libxml2 # Provides xmllint
]
