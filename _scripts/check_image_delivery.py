"""Verify image metadata and report coverage in a built One World site."""

import argparse
import json
import re
from functools import cache
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit

import yaml
from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
RATIO = re.compile(
    r'\.e-content img\[src\$=("(?:[^"\\]|\\.)*")\] '
    r'\{ aspect-ratio: auto (\d+) / (\d+); \}'
)


class ImageMarkup(HTMLParser):
    VOID = set("area base br col embed hr img input link meta param source track wbr".split())

    def __init__(self, html):
        super().__init__()
        self.ratios = {}
        self.cards = []
        self.lazy = set()
        self.stack = []
        self.style_key = None
        self.feed(html)

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        classes = (attrs.get("class") or "").split()
        if tag not in self.VOID:
            self.stack.append((tag, "e-content" in classes))
        if tag == "style":
            self.style_key = attrs.get("data-article-image-ratios")
        if tag == "img" and attrs.get("src"):
            src = attrs["src"]
            if attrs.get("loading") == "lazy" and any(inside for _, inside in self.stack):
                self.lazy.add(src)
            if "chulapa-indexcard-img" in classes:
                self.cards.append(attrs)

    def handle_data(self, data):
        if self.style_key:
            self.ratios[self.style_key] = {
                json.loads(src): (int(width), int(height))
                for src, width, height in RATIO.findall(data)
            }

    def handle_endtag(self, tag):
        if tag == "style":
            self.style_key = None
        for index in range(len(self.stack) - 1, -1, -1):
            if self.stack[index][0] == tag:
                del self.stack[index:]
                break


@cache
def local_image(directory, url):
    path = directory / unquote(urlsplit(url).path).lstrip("/")
    with Image.open(path) as image:
        return image.size, path.stat().st_size


def verify(site):
    data = ROOT / "_data"
    ratios = yaml.safe_load((data / "article_image_ratios.yml").read_text(encoding="utf-8"))
    covers = set(yaml.safe_load((data / "listing_thumbnails.yml").read_text(encoding="utf-8")))
    expected = {}
    errors = []
    for key, images in ratios.items():
        expected[key] = {}
        for src, ratio in images.items():
            try:
                size = tuple(int(value) for value in ratio.split("/"))
                expected[key][src] = size
                if size != local_image(ROOT, src)[0]:
                    errors.append(f"{key}: incorrect dimensions for {src}")
            except (OSError, ValueError) as error:
                errors.append(f"{key}: cannot verify {src}: {error}")

    previews = {}
    for cover in covers:
        preview = "/assets/img/cards/series/" + cover.rsplit("/", 1)[-1]
        try:
            original_size, original_bytes = local_image(ROOT, cover)
            preview_size, preview_bytes = local_image(ROOT, preview)
            if original_size[0] != 1200 or preview_size != (800, 450) or preview_bytes >= original_bytes:
                errors.append(f"{cover}: preview must be 800 × 450 and smaller than its 1200 px cover")
            previews[cover] = (preview, original_bytes - preview_bytes)
        except OSError as error:
            errors.append(f"{cover}: cannot verify thumbnail assets: {error}")

    emitted = set()
    used_covers = set()
    figures = 0
    figure_bytes = 0
    cards = 0
    for file in sorted(site.rglob("*.html")):
        relative = file.relative_to(site).as_posix()
        markup = ImageMarkup(file.read_text(encoding="utf-8"))
        for key, images in markup.ratios.items():
            emitted.add(key)
            if images != expected.get(key):
                errors.append(f"{relative}: rendered ratios differ from the registry for {key}")
            for src in images:
                if not any(img.endswith(src) for img in markup.lazy):
                    errors.append(f"{relative}: ratio has no matching lazy image for {src}")
                try:
                    figure_bytes += local_image(site, src)[1]
                    figures += 1
                except OSError as error:
                    errors.append(f"{relative}: missing figure {src}: {error}")

        if relative != "index.html" and not relative.startswith("blog/"):
            continue
        for image in markup.cards:
            cover = urlsplit(image["src"]).path
            if cover not in previews:
                continue
            preview = previews[cover][0]
            candidates = [
                (urlsplit(url).path, width)
                for url, width in re.findall(r"(\S+)\s+(\d+w)", image.get("srcset", ""))
            ]
            if candidates != [(preview, "800w"), (cover, "1200w")]:
                errors.append(f"{relative}: incorrect responsive candidates for {cover}")
                continue
            if not all((site / unquote(path).lstrip("/")).is_file() for path, _ in candidates):
                errors.append(f"{relative}: missing responsive candidate for {cover}")
                continue
            cards += 1
            used_covers.add(cover)

    if not emitted:
        errors.append("No registered article ratios were rendered. Use a full Jekyll build.")
    if not cards:
        errors.append("No registered listing thumbnails were rendered.")
    print(f"Figures: {figures} across {len(emitted)} pages, {figure_bytes:,} file bytes covered.")
    print(f"Listing: {cards} card placements using {len(used_covers)} of {len(covers)} registered previews.")
    print(f"Distinct rendered previews are {sum(previews[key][1] for key in used_covers):,} bytes lighter.")
    for key in sorted(expected.keys() - emitted):
        if not key.startswith("_drafts/"):
            print(f"Not rendered: {key}")
    for error in errors:
        print(f"ERROR: {error}")
    return not errors


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--site", type=Path, default=ROOT / "_site")
    args = parser.parse_args()
    raise SystemExit(0 if verify(args.site) else 1)
