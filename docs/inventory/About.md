# PotPlayer About inventory

## Evidence

The PotPlayer About dialog is visible through the Main menu at `F1` and in
the System Info screenshot group.

| Evidence | Visible content |
|---|---|
| `Main.md` / menu inventory | **About...** is in the main menu with `F1`. |
| `System Info.txt` pages 30–32 | **About PotPlayer** with program info, copyright
  info, version history, command line, and keyboard shortcut sections. |
| Other menu inventories | The enclosing menu consistently links About to
  `F1`; no Linux-specific program/copyright text is established. |

## Linux `.deb` status

The existing `RpAboutDialog` shows the Rein Player logo, app name, package
version/build, description, and source repository. It now also shows the
platform/architecture, Dart/Flutter runtime details, package app name/build,
copyable application summary, and links for source and GPL v3 license.

PotPlayer copyright/version-history text is not copied or attributed to
Rein Player. The `.deb` is described with the repository's GPL v3 license
only where the license file is available from the source repository.

## Validation

- 360 tests pass serially, including About metadata/localization tests.
- Static analysis has no warnings or errors.
- Linux release and `.deb` builds pass with Flutter 3.50.4.
- Manual checks: F1 opens About, source/license external links open, copy
  app info is placed on the text clipboard, and package version/build matches
  the `.deb`.
