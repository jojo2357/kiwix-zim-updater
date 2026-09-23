#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
script="$root/kiwix-zim-updater.sh"
work=$(mktemp -d)

set +e
printf '%s\n' 'wikipedia_en_all_maxi_2024-11.zim' | grep -oP '\d{4}-\d{2}[a-z]?(?=\.zim$)' >"$work/red.out" 2>"$work/red.err"
red=$?
set -e
[ "$red" -ne 0 ]
grep -q "invalid option" "$work/red.err"

funcs=$(awk '
  /^pcre_out\(\) \{/ {p=1}
  p {print}
  /^}$/ && p {exit}
' "$script")
eval "$funcs"

got=$(printf '%s\n' 'wikipedia_en_all_maxi_2024-11.zim' | pcre_out '\d{4}-\d{2}[a-z]?(?=\.zim$)')
[ "$got" = "2024-11" ]
year=$(printf '%s\n' "$got" | pcre_out '\d{4}(?=-\d{2})')
month=$(printf '%s\n' "$got" | pcre_out '(?<=\d{4}-)\d{2}')
[ "$year" = "2024" ]
[ "$month" = "11" ]
hash=$(printf '%s\n' '<hash type="sha-256">aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa</hash>' | pcre_out -i '(?<="sha-256">)[a-f\d]{64}(?=<)')
[ "$hash" = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa" ]
if grep -q 'grep -P' "$script"; then
  echo "script still calls grep -P" >&2
  exit 1
fi
/bin/bash -n "$script"
echo "kiwix pcre darwin ok (grep -P exit $red, date $got)"
rm -rf "$work"
