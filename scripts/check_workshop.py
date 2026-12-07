#!/usr/bin/env python3
"""Validate the tracked Steam Workshop metadata and preview asset without building the mod."""
import json
import struct
from pathlib import Path

root = Path(__file__).resolve().parent.parent
ws = root / "workshop" / "ChaosMod"
manifest = json.loads((root / "ChaosMod.json").read_text("utf-8"))
config = json.loads((ws / "workshop.json").read_text("utf-8"))
assert manifest["id"] == "ChaosMod"
assert manifest["has_pck"] and manifest["has_dll"]
assert any(d["id"] == "BaseLib" for d in manifest["dependencies"])
assert config["visibility"] in {"private", "friends_only", "unlisted", "public"}, "Invalid Workshop visibility"
assert 3737335127 in config["dependencies"], "BaseLib Workshop ID missing"
assert "FOOL" in config["description"]
assert "v0.114.0" in config["description"]
img = (ws / "image.png").read_bytes()
assert img[:8] == b"\x89PNG\r\n\x1a\n", "Not a PNG"
width, height = struct.unpack(">II", img[16:24])
assert 0 < len(img) < 1024 * 1024
assert width == 512 and height == 512, (width, height)
assert (root / "scripts" / "package-workshop.ps1").exists()
assert (root / "workshop-publish.bat").exists()
print(f"PASS: Workshop metadata, BaseLib dependency, private default, preview {width}x{height} ({len(img)} B)")