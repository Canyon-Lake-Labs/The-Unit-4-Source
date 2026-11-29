<p align="center">
  <img src="assets/unit4-banner.svg" alt="The Unit 4 — RBMK-1000 control room" width="100%">
</p>

<p align="center">
  <strong>Source-available</strong> ·
  <a href="LICENSE">CLL License 2.0</a> ·
  Roblox control-room simulator
</p>

# The Unit 4 Source

Roblox place source for **The Unit 4**, a nuclear power plant control-room
simulator by Canyon Lake Labs.

## Files

- `modernbackup.rbxl` — canonical modern source with the updated CLL-branded
  main menu.
- `Unit 4 Modern Backup 2.rbxl`, `the unit 4 modern days backup.rbxl`,
  `the unit 4 backup.rbxl` — retained historical backups. They are not the
  canonical source and may contain older UI.

The place files are binary Roblox places. Open them in Roblox Studio to edit or
publish. The original UI is driven by `StarterPlayer.StarterPlayerScripts.MainMenu`;
the updated menu adds the CLL identity, animated navigation, live-grid backdrop,
RBMK panel, hover/glow treatment, source-build badge, and a license footer. The
readable copy is `src/MainMenu.lua`; keep it in sync when changing the place in
Studio. Game mechanics and the camera fly-through are unchanged.

## Contributors

The Unit 4 includes contributions from people beyond Canyon Lake Labs.
Original modelling and programming are credited to Delw2304; community members
also contributed models, scripts, testing, and feedback. Third-party components
such as Adonis Admin in some historical backups remain under their own licenses.
See [CONTRIBUTORS.md](CONTRIBUTORS.md) for the current record.

## License

Original Canyon Lake Labs material is licensed under **The Canyon Lake Labs
License, Version 2.0** (`LicenseRef-CLL-2.0`). See [LICENSE](LICENSE) and
[NOTICE.md](NOTICE.md). This is a source-available, all-rights-reserved license,
not an open-source license.

Roblox default objects and the third-party Adonis admin loader in older backups
remain under their own terms.
