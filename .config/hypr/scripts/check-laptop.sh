#!/usr/bin/env bash
# Run from either the deployed tree or a checkout. Does not reload the desktop.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
if grep -Eq '^env = (AQ_DRM_DEVICES|WLR_DRM_DEVICES|NVD_BACKEND),' "$root/hypr/conf/custom.conf"; then
    echo 'FAIL: desktop-specific GPU override remains' >&2
    exit 1
fi
grep -q 'size = 3' "$root/hypr/conf/decorations/everforest-glass.conf"
grep -q 'passes = 1' "$root/hypr/conf/decorations/everforest-glass.conf"
grep -q '/usr/bin/python3.*wallcolors.py' "$root/hypr/scripts/wallpaper.sh"
bash -n "$root/hypr/scripts/wallpaper.sh"
/usr/bin/python3 - "$root" <<'PY'
import os, pathlib, shutil, subprocess, sys, tempfile
from PIL import Image
root = pathlib.Path(sys.argv[1])
with tempfile.TemporaryDirectory(prefix="dotfiles-check-", dir=os.environ.get("JCODE_SCRATCH_DIR")) as tmp:
    home = pathlib.Path(tmp)
    for app in ("hypr", "waybar", "tmux"):
        (home / ".config" / app).mkdir(parents=True)
    image = home / "wallpaper with spaces.png"
    Image.new("RGB", (32, 32), (60, 140, 80)).save(image)
    accent = subprocess.check_output(
        ["/usr/bin/python3", str(root / "hypr/scripts/wallcolors.py"), str(image)],
        env={**os.environ, "HOME": tmp}, text=True).strip()
    assert len(accent) == 7 and accent.startswith("#"), accent
    int(accent[1:], 16)
    assert "$rice_active_border" in (home / ".config/hypr/colors-rice.conf").read_text()
    assert "@define-color ef_green" in (home / ".config/waybar/rice-palette.css").read_text()
    assert (home / ".config/tmux/rice-colors.conf").is_file()
    assert (home / ".cache/rice/nvim-palette.json").is_file()

    # wallpaper.sh: a path with spaces, blur disabled at 0x0, and a square thumbnail.
    (home / ".config/ml4w/settings").mkdir(parents=True)
    (home / ".config/ml4w/settings/blur.sh").write_text("0x0\n")
    shutil.copy(root / "ml4w/library.sh", home / ".config/ml4w/library.sh")
    (home / ".config/hypr/scripts").mkdir(parents=True, exist_ok=True)
    shutil.copy(root / "hypr/scripts/wallcolors.py", home / ".config/hypr/scripts/wallcolors.py")
    for app in ("waybar", "nwg-dock-hyprland"):
        (home / ".config" / app).mkdir(parents=True, exist_ok=True)
        launch = home / ".config" / app / "launch.sh"
        launch.write_text("#!/bin/sh\nexit 0\n")
        launch.chmod(0o755)
    wall = home / "wall paper with spaces.png"
    Image.new("RGB", (40, 20), (60, 140, 80)).save(wall)
    run = subprocess.run(
        ["bash", str(root / "hypr/scripts/wallpaper.sh"), str(wall)],
        env={**os.environ, "HOME": tmp}, capture_output=True, text=True, timeout=60)
    assert run.returncode == 0, run.stderr
    cache = home / ".cache/ml4w/hyprland-dotfiles"
    blurred, square = cache / "blurred_wallpaper.png", cache / "square_wallpaper.png"
    assert blurred.is_file(), "blurred wallpaper was not written with blur=0x0"
    assert square.is_file(), "square wallpaper was not written"
    assert any((cache / "wallpaper-generated").glob("blur-0x0-off-*")), "blur cache missing"
    assert Image.open(square).size == (20, 20), Image.open(square).size  # centered crop
print("PASS: laptop settings, wallpaper syntax, and palette generation")
PY
