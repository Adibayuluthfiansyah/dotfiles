#!/usr/bin/env bash
# Build privately. No system installation or plugin replacement.
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
[[ $(pacman -Q folio) == 'folio 0.8.7-1' ]] || { echo 'Unsupported Folio package' >&2; exit 1; }
archive=$(realpath "${1:?Supply the official Folio v0.8.7 source tarball}")
echo "a86ef55981056b302e5bf60cf2070c68ebd974c3077f47fd0e39a6c343278970  $archive" | sha256sum -c -
work=$(mktemp -d)
cd "$work"
echo "Working directory: $work"
tar -xzf "$archive" --no-same-owner
patch --batch --fuzz=0 -d folio-0.8.7 -p1 < "$here/patches/folder-relief.patch"
pacman -Q folio qt6-base qt6-declarative > packages
cmake -G Ninja -S folio-0.8.7 -B build -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=ON
cmake --build build --target folio -j2
(cd build; sha256sum folio ../packages > SHA256SUMS)
echo "Built $work/build/folio"
