#!/bin/sh
# Install ntkit into a host's skills directory. Claude reads autocomplete hints at the top level.
#   install.sh [--claude] DIR            install; refuses when an installed copy differs
#   install.sh [--claude] --list DIR     report each skill as same, differs or missing; changes nothing
#   install.sh [--claude] --update DIR   install, moving differing copies aside to DIR/.ntkit-replaced-<time>/
# --list and --update also name installed *-nt folders this checkout does not ship (other kits or
# skills ntkit removed). They are never touched; move or delete them yourself by name.
set -eu
claude=0; mode=install
while [ "$#" -gt 1 ]; do
  case $1 in
    --claude) claude=1 ;;
    --list|--update)
      [ "$mode" = install ] || { echo 'install.sh: use one of --list and --update' >&2; exit 2; }
      mode=${1#--} ;;
    *) break ;;
  esac
  shift
done
if [ "$#" -ne 1 ] || [ -z "$1" ] || [ "${1#--}" != "$1" ]; then
  echo 'Usage: install.sh [--claude] [--list | --update] SKILLS_DIRECTORY' >&2
  exit 2
fi
root=$(cd "$(dirname "$0")" && pwd)
if [ "$mode" = list ]; then
  [ -d "$1" ] || { echo "No such directory: $1" >&2; exit 2; }
  dest=$(cd -- "$1" && pwd -P)
  stage=$(mktemp -d)
else
  mkdir -p -- "$1"
  dest=$(cd -- "$1" && pwd -P)
  stage=$(mktemp -d "$dest/.ntkit-install.XXXXXX")
fi
trap 'rm -rf -- "$stage"' EXIT
trap 'exit 1' HUP INT TERM

differs=""
for skill in "$root"/skills/*; do
  name=${skill##*/}
  cp -R "$skill" "$stage/$name"
  if [ "$claude" -eq 1 ]; then
    # Keep the original YAML scalar, including any escapes, in the Claude-specific copy.
    awk 'NR == 1 { header = 1 } NR > 1 && /^---$/ { header = 0 }
         header && /^  argument-hint: / { hint = substr($0, 3) }
         !header && hint { print hint; hint = "" }
         { print }' "$skill/SKILL.md" > "$stage/$name/SKILL.md"
  fi
  if [ -e "$dest/$name" ] || [ -L "$dest/$name" ]; then
    if [ -L "$dest/$name" ] || ! diff -qr "$stage/$name" "$dest/$name" >/dev/null; then
      state=differs; differs="$differs $name"
    else
      state=same
    fi
  else
    state=missing
  fi
  [ "$mode" = install ] || printf '%s\t%s\n' "$state" "$name"
  if [ "$mode" = install ] && [ "$state" = differs ]; then
    echo "Existing skill differs: $dest/$name. Move it aside, or rerun with --update." >&2
    exit 1
  fi
done

if [ "$mode" != install ]; then
  for d in "$dest"/*-nt; do
    [ -e "$d" ] || continue
    [ -d "$root/skills/${d##*/}" ] || printf 'not-ntkit\t%s\n' "${d##*/}"
  done
fi
[ "$mode" = list ] && exit 0

if [ -n "$differs" ]; then
  aside="$dest/.ntkit-replaced-$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$aside"
  for name in $differs; do mv "$dest/$name" "$aside/"; done
  echo "Moved $(echo $differs | wc -w | tr -d ' ') differing skill(s) to $aside"
fi
for skill in "$stage"/*; do
  target=$dest/${skill##*/}
  [ -d "$target" ] || mv "$skill" "$dest/"
done
echo "Installed ntkit skills in $dest"
