#!/usr/bin/env bash
# Save a handoff document read from stdin.
#
#   bash save.sh project|user <slug> <<'MARKER'
#   ...document...
#   MARKER
#
# project: writes <repo root>/.devloop/handoffs/<date>-<slug>.md, content unchanged.
# user:    writes ~/.devloop/handoffs/<date>-<slug>.md. Relative paths that exist under the
#          repo root are expanded to absolute paths; relative-looking paths left in inline
#          code spans make it refuse, listing them, so the caller can rewrite them.
#
# Never creates .devloop itself and never runs git. A project handoff's .devloop is the shared
# check's answer (plugins/devloop/scripts/require-devloop.sh). A user handoff expands paths
# against the checkout you are in: the nearest directory, walking up, with a .git entry. Writes
# nothing unless every check passes.
# Exit: 0 saved, 2 usage, 3 relative paths refused, 4 .devloop missing or not a repo.
set -uo pipefail

usage() { echo "error: usage: bash save.sh project|user <slug> < document (slug: lowercase letters, digits, hyphens). Nothing written."; exit 2; }

mode="${1:-}"; slug="${2:-}"
case "$mode" in project|user) ;; *) usage ;; esac
[[ "$slug" =~ ^[a-z0-9][a-z0-9-]{0,59}$ ]] || usage

find_root() {
  local d; d="$(pwd -P)"
  while :; do
    if [ -e "$d/.git" ]; then echo "$d"; return 0; fi
    [ "$d" = "/" ] && return 1
    d="$(dirname "$d")"
  done
}
root="$(find_root || true)"

if [ "$mode" = project ]; then
  require="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../scripts" 2>/dev/null && pwd)/require-devloop.sh"
  if [ ! -f "$require" ]; then
    echo "error: the shared check $require was not found. Nothing written."
    exit 4
  fi
  result="$(bash "$require" handoff)"
  status="${result%% *}"; rest="${result#* }"; path="${rest%: *}"
  if [ "$status" = no-repo ] || [ -z "$root" ]; then
    echo "error: $(pwd -P) is not inside a git repository, so there is no project .devloop/. Nothing written."
    exit 4
  fi
  case "$status" in
    ok) base="$rest" ;;
    missing|not-a-directory) base="$path" ;;
    *) echo "error: the shared check gave an unexpected answer: $result. Nothing written."; exit 4 ;;
  esac
  rerun="/devloop:handoff"
else
  if [ -z "${HOME:-}" ]; then echo "error: HOME is not set. Nothing written."; exit 4; fi
  base="$HOME/.devloop"
  rerun="/devloop:handoff user"
fi

if [ ! -d "$base" ]; then
  if [ -e "$base" ]; then
    echo "error: $base exists but is not a directory. Nothing written."
  else
    echo "error: $base does not exist: devloop is not set up here. Run /devloop:init first, then $rerun again. Nothing written."
  fi
  exit 4
fi

dir="$base/handoffs"
stamp="$(date +%Y-%m-%d-%H%M)"
file="$dir/$stamp-$slug.md"; n=2
while [ -e "$file" ]; do file="$dir/$stamp-$slug-$n.md"; n=$((n + 1)); done

SAVE_MODE="$mode" SAVE_ROOT="$root" SAVE_DIR="$dir" SAVE_FILE="$file" /usr/bin/perl -e '
use strict; use warnings;
my ($mode, $root, $dir, $file) = @ENV{qw(SAVE_MODE SAVE_ROOT SAVE_DIR SAVE_FILE)};
binmode STDIN; binmode STDOUT;
my $doc = do { local $/; <STDIN> } // "";
if ($doc !~ /\S/) { print "error: the document is empty. Nothing written.\n"; exit 2; }

my (@expanded, %seen);
if ($mode eq "user") {
  # Expand relative paths that exist under the repo root, anywhere in the document.
  if ($root ne "") {
    $doc =~ s{(?<![\w./~\@:\$-])((?:\./)?\.?[\w\@+-][\w.\@+-]*(?:/[\w.\@+-]+)*/?)}{expand($1)}ge;
  }
  # Refuse relative-looking paths left in inline code spans (outside fenced blocks).
  my %ext = map { $_ => 1 } qw(md markdown mdx txt rst ts tsx js jsx mjs cjs json jsonc yaml yml
    toml py go rs sh bash zsh rb java kt c h cc cpp hpp cs swift html css scss sql lock env ini
    cfg conf xml csv tf tfvars hcl mod sum gradle vue svelte proto graphql ipynb);
  my (@bad, $fence); my $n = 0;
  for my $line (split /\n/, $doc, -1) {
    $n++;
    if ($line =~ /^\s*(```|~~~)/) { $fence = !$fence; next; }
    next if $fence;
    while ($line =~ /`([^`]+)`/g) {
      for my $t (split /\s+/, $1) {
        (my $c = $t) =~ s/^["\x27(\[]+//; $c =~ s/["\x27)\],;:.]+$//;
        next if $c eq "" || $c =~ m{^/} || $c =~ m{://} || $c =~ /^[\@\$-]/;
        my $flag = $c =~ /^~/
          || ($c =~ m{/} && $c =~ m{^[\w.\@+-]+(?:/[\w.\@+-]*)+$})
          || ($c =~ /^[\w.+-]+\.([A-Za-z][A-Za-z0-9]*)$/ && $ext{lc $1});
        push @bad, "line $n: `$c`" if $flag;
      }
    }
  }
  if (@bad) {
    print "refused: a user handoff is read from another project, so every file reference must be a full absolute path. ",
          "Rewrite these as absolute paths (or, if one is not a file, take it out of backticks) and run save.sh again. Nothing written.\n";
    print "  $_\n" for @bad;
    exit 3;
  }
}

sub expand {
  my $tok = shift;
  my ($core, $trail) = $tok =~ /^(.*?)([.,;:]*)$/s;
  return $tok unless $core =~ m{[/.]};
  (my $rel = $core) =~ s{^\./}{};
  return $tok if $rel eq "" || $rel =~ m{(?:^|/)\.\.(?:/|$)} || !-e "$root/$rel";
  my $abs = "$root/$rel";
  push @expanded, "$core -> $abs" unless $seen{$core}++;
  return $abs . $trail;
}

unless (-d $dir) { mkdir $dir or do { print "error: could not create $dir: $!. Nothing written.\n"; exit 1; }; }
use Fcntl qw(O_WRONLY O_CREAT O_EXCL);
sysopen(my $fh, $file, O_WRONLY | O_CREAT | O_EXCL) or do { print "error: could not create $file: $!. Nothing written.\n"; exit 1; };
binmode $fh; print $fh $doc; close $fh or do { print "error: could not write $file: $!\n"; exit 1; };
print "expanded: $_\n" for @expanded;
' || exit $?

echo "saved $file"
