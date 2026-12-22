# Folio folder relief

Optional visual patch for Arch Folio 0.8.7-1. Only the grid folder drawing
in FileTile.qml changes. It follows the Folio accent, shows paper for nonempty
folders and animates on hover. The chooser keeps its original drawing.

Build outside the repository with Folio, its Qt development libraries,
CMake, Ninja, patch, a C++ compiler and desktop-file-utils available.
Run these commands from the repository root. Do not Stow this directory.

```sh
curl -fL https://codeload.github.com/omacom/folio/tar.gz/refs/tags/v0.8.7 -o "$HOME/.cache/folio-0.8.7.tar.gz"
./folio/build.sh "$HOME/.cache/folio-0.8.7.tar.gz"
```

Pass the printed binary path to the installer after testing it.

```sh
./folio/activate.sh /tmp/REPLACE_WITH_BUILD_DIRECTORY/build/folio
```

Files and Super+E use folio.desktop. The installer refuses existing user
overrides. It keeps the private build under the user data directory. When
Folio or Qt packages change or the binary fails verification, the launcher
uses /usr/bin/folio. Revalidate the patch before rebuilding. The command
`folio` on PATH and system D-Bus entries remain stock.

To return to stock, close the custom windows when convenient and move only
this override and build aside. The desktop ID still resolves to system Files.

```bash
(
  set -eu
  data=${XDG_DATA_HOME:-$HOME/.local/share}
  app=$data/morn1ngst4r/folio
  entry=$data/applications/folio.desktop
  test "$entry" -ef "$app/folio.desktop"
  save=$(mktemp -d "$data/morn1ngst4r/disabled.XXXXXXXX")
  mv "$entry" "$save/"
  mv "$app" "$save/"
  echo "$save"
)
```
