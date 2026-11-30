# Godot workspace

This repository contains the Godot engine acquisition workflow and original game projects.

## Current project

### NEXUS: AETHER CLASH
An original 3D anime-inspired third-person arena fighter prototype for Android, built with Godot 4.7.2.

- Project: [games/nexus-aether-clash](games/nexus-aether-clash/)
- Design brief: [game-brief.md](games/nexus-aether-clash/docs/game-brief.md)
- Controls, setup and current limitations: [project README](games/nexus-aether-clash/README.md)
- Development branch: `game/nexus-aether-clash`

The project is an early playable slice with Kairo, AI rivals, close combat, an Aether projectile, dash, an area ultimate, touch controls, three waves, pause and restart. It is not yet an Android APK; export templates, Android SDK/JDK configuration, signing and device testing remain.

## Godot acquisition

The `.github/workflows/acquire-godot.yml` workflow downloads and verifies the official Godot 4.7.2 Linux editor and Android export templates.
