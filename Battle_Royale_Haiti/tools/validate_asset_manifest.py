#!/usr/bin/env python3
"""Validate the Battle Royale Haiti asset manifest without downloading large assets."""
from __future__ import annotations

import json
import sys
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "asset-manifest.json"


def fail(message: str) -> None:
    print(f"ERROR: {message}")
    raise SystemExit(1)


def main() -> None:
    if not MANIFEST.is_file():
        fail(f"manifest not found: {MANIFEST}")
    try:
        data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        fail(f"cannot read valid JSON manifest: {exc}")

    if data.get("project") != "Battle Royale Haïti":
        fail("unexpected project name")
    if data.get("engine") != "Godot 4.8":
        fail("engine target must remain Godot 4.8")

    concepts = data.get("concept_images")
    if not isinstance(concepts, list) or not concepts:
        fail("concept_images must be a non-empty list")

    names: set[str] = set()
    for index, item in enumerate(concepts, start=1):
        if not isinstance(item, list) or len(item) != 2:
            fail(f"concept #{index} must be [name, url]")
        name, url = item
        if not isinstance(name, str) or not name.strip():
            fail(f"concept #{index} has an empty name")
        if name in names:
            fail(f"duplicate concept name: {name}")
        names.add(name)
        parsed = urlparse(url if isinstance(url, str) else "")
        if parsed.scheme != "https" or not parsed.netloc:
            fail(f"concept #{index} has an invalid HTTPS URL")

    model = data.get("mikael_3d", {})
    if not urlparse(model.get("rigged_glb", "")).scheme == "https":
        fail("Mikaël rigged GLB URL must use HTTPS")
    if not urlparse(model.get("unrigged_backup", "")).scheme == "https":
        fail("Mikaël backup GLB URL must use HTTPS")
    if model.get("bones") != 52:
        fail("expected 52 bones in the recorded Mikaël rig")
    if model.get("vertices") != 4440:
        fail("expected 4,440 vertices in the recorded Mikaël model")
    if model.get("baked_animation_clips") != 0:
        fail("do not claim baked animation clips until they are actually present")

    validation = data.get("validation", {})
    for key in ("android_device_test", "android_export", "visual_pose_review", "fps_memory_thermal_profile"):
        if key not in validation:
            fail(f"missing explicit validation status: {key}")

    print("BRH ASSET MANIFEST: PASS")
    print(f"Concept images tracked: {len(concepts)}")
    print("Rigged Mikaël model: 52 bones / 4,440 vertices")
    print("Baked animation clips: 0 (procedural animation only)")
    print("Android/device performance validation: explicitly tracked")


if __name__ == "__main__":
    main()
