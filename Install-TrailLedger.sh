#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
target="${1:-$HOME/Faugus/battlenet/drive_c/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns}"
source_folder="$PWD/TrailLedger"
live="$target/TrailLedger"
if [[ ! -d "$target" || ! -f "$source_folder/TrailLedger.toc" || -L "$live" || "$source_folder" -ef "$live" ]]; then
  echo 'Check the source and WoW Forever AddOns directory.' >&2
  exit 1
fi
if [[ -e "$live" && ! -f "$live/TrailLedger.toc" ]]; then
  echo 'Existing folder does not look like Trail Ledger. Exiting safely.' >&2
  exit 1
fi
if [[ -e "$live" ]] && diff -qr "$source_folder" "$live" >/dev/null; then echo 'Already installed and verified.'; exit 0; fi
if [[ -f TrailLedger.sha256 ]]; then sha256sum --check --quiet TrailLedger.sha256; fi
stage=$(mktemp -d "$target/.TrailLedger-install.XXXXXX")
backup=""
swapped=0
finish(){
  if [[ "$swapped" == 0 && -n "$backup" && -d "$backup/TrailLedger" && ! -e "$live" ]]; then mv -- "$backup/TrailLedger" "$live"; fi
  if [[ -d "$stage" ]]; then rm -rf -- "$stage"; fi
}
trap finish EXIT
cp -a -- "$source_folder" "$stage/TrailLedger"
diff -qr "$source_folder" "$stage/TrailLedger"
if [[ -d "$live" ]]; then
  mkdir -p "$target/../TrailLedger-backups"
  backup=$(mktemp -d "$target/../TrailLedger-backups/$(date +%Y%m%d-%H%M%S)-XXXXXX")
  mv -- "$live" "$backup/TrailLedger"
  echo "Backup saved in $backup"
fi
mv -- "$stage/TrailLedger" "$live"
if ! diff -qr "$source_folder" "$live"; then
  mv -- "$live" "$stage/failed"
  echo 'Verification failed. Rolling back.' >&2
  exit 1
fi
swapped=1
echo "Installed and verified in $live"
grep '^## Version:' "$live/TrailLedger.toc"
echo 'Restart WoW Forever and type /trail menu.'
