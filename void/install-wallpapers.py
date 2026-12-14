"""Install missing images from the public wallpapers repository."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import subprocess
import sys
import tempfile


def download(url, *args):
    return subprocess.run(
        ["curl", "-fsSL", "--retry", "3", "--connect-timeout", "15",
         "--max-time", "180", *args, url],
        check=True,
        stdout=subprocess.PIPE,
    ).stdout


def install_image(image, destination):
    name = image["name"]
    target = destination / name
    if target.exists() or target.is_symlink():
        return True
    url = image["download_url"]
    if not url or not url.startswith("https://raw.githubusercontent.com/Antiquay/wallpapers/"):
        print(f"Invalid source URL for {name}", file=sys.stderr)
        return False

    with tempfile.NamedTemporaryFile(dir=destination, prefix=".wallpaper-") as item:
        try:
            download(url, "-o", item.name)
            temporary = Path(item.name)
            temporary.chmod(0o644)
            target.hardlink_to(temporary)
        except FileExistsError:
            pass
        except (OSError, subprocess.CalledProcessError) as error:
            print(f"Could not download {name}: {error}", file=sys.stderr)
            return False
    return True


def main():
    destination = Path(sys.argv[1])
    try:
        entries = json.loads(download("https://api.github.com/repos/Antiquay/wallpapers/contents"))
    except (OSError, subprocess.CalledProcessError, ValueError) as error:
        print(f"Could not list wallpapers: {error}", file=sys.stderr)
        return 1
    extensions = {".avif", ".bmp", ".gif", ".jpeg", ".jpg", ".png", ".webp"}
    images = [
        item for item in entries
        if item["type"] == "file" and Path(item["name"]).name == item["name"]
        and Path(item["name"]).suffix.lower() in extensions
    ]
    if not images:
        print("No wallpapers found in the repository.", file=sys.stderr)
        return 1
    with ThreadPoolExecutor(max_workers=4) as pool:
        results = list(pool.map(lambda image: install_image(image, destination), images))
    print(f"Wallpapers available: {sum(results)}/{len(results)}")
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
