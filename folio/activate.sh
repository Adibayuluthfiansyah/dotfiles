#!/usr/bin/env bash
# Install a private build and shadow only the Files desktop entry.
set -euo pipefail
umask 077
here=$(cd -- "$(dirname -- "$0")" && pwd)
bin=$(realpath "${1:?Pass the path to build/folio}")
build=$(dirname -- "$bin")
[[ $bin == "$build/folio" ]]
(cd "$build"; sha256sum -c SHA256SUMS)
pacman -Q folio qt6-base qt6-declarative | cmp - "$build/../packages"
dir=${XDG_DATA_HOME:-$HOME/.local/share}
app=$dir/morn1ngst4r/folio
entry=$dir/applications/folio.desktop
[[ $app =~ ^/[a-zA-Z0-9_./-]+$ && -x $bin && -f $bin ]] || exit 1
[[ $(pacman -Q folio) == 'folio 0.8.7-1' ]] || exit 1
[[ ! -e $entry && ! -L $entry ]] || { echo "Existing override: $entry" >&2; exit 1; }
grep -Fxq 'Exec=folio %U' /usr/share/applications/folio.desktop
mkdir -p "$dir/morn1ngst4r" "$dir/applications"
mkdir "$app"
install -m 700 "$bin" "$app/folio"
install -m 700 "$here/launch" "$app/launch"
cp "$build/../packages" "$app/packages"
sed "s|^Exec=folio %U$|Exec=$app/launch %U|" /usr/share/applications/folio.desktop > "$app/folio.desktop"
desktop-file-validate "$app/folio.desktop"
cmp "$bin" "$app/folio"
(cd "$app"; sha256sum folio packages > SHA256SUMS; sha256sum -c SHA256SUMS)
ln "$app/folio.desktop" "$entry"
