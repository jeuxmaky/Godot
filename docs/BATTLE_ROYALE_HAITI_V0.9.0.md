# Battle Royale Haïti — source v0.9.0

This repository contains the parachute subsystem source. The complete Godot project and binary assets are distributed separately in the verified v0.9.0 archive.

- Engine target: Godot 4.8
- Source archive: https://cdn.creativeclaw.co/u/06f4fc34/zips/34dc5b61-e7ec-400a-9a59-c7605b21df90.zip
- SHA-256: `1dbf2baea8e4413dd65ea1e269757988850515301b0ddf7fcf29ec81d671d12c`
- Archive contents verified: 296 files, 24 generated concept images, rigged Mikaël GLB, QA and pipeline documentation.
- Main menu and gameplay scenes were launched headlessly with Godot 4.8 during the v0.9.0 build. This does not replace Android-device testing or visual review.

## GitHub validation

The workflow `.github/workflows/brh-godot48-validation.yml` downloads the exact archive, verifies its SHA-256, imports it with Godot 4.8, launches the main menu and gameplay scenes, and runs the project's static QA script when present.

The large binary project archive is intentionally not committed to Git: the repository remains lightweight and the release archive is checksum-pinned.
