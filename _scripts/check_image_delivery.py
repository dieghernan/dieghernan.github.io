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
        self.images = set()
        self.stack = []
        self.style_key = None
        self.source = None
        self.feed(html)

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        classes = (attrs.get("class") or "").split()
        if tag not in self.VOID:
            self.stack.append((tag, "e-content" in classes))
        if tag == "style":
            self.style_key = attrs.get("data-article-image-ratios")
        if tag == "picture":
            self.source = None
        if tag == "source":
            self.source = attrs.get("srcset")
        if tag == "img" and attrs.get("src"):
            src = attrs["src"]
            if any(inside for _, inside in self.stack):
                self.images.add(src)
            if "chulapa-indexcard-img" in classes:
                self.cards.append((attrs["src"], self.source))

    def handle_data(self, data):
        if self.style_key:
            self.ratios[self.style_key] = {
                json.loads(src): (int(width), int(height))
                for src, width, height in RATIO.findall(data)
            }

    def handle_endtag(self, tag):
        if tag == "picture":
            self.source = None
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


def image_key(url, site_host):
    """Keep remote query strings, which can select different crops."""
    parts = urlsplit(url)
    if parts.hostname and parts.hostname != site_host:
        return url
    return parts.path


def small_covers(site_host):
    """Map each cover with an image_small to that lighter copy."""
    covers = {}
    for file in sorted((ROOT / "collections").glob("_p*/*.md")):
        text = file.read_text(encoding="utf-8")
        page = yaml.safe_load(text.split("---", 2)[1]) or {}
        if page.get("image_small"):
            cover = page.get("social_image") or page["header_image"]
            covers[image_key(cover, site_host)] = image_key(page["image_small"], site_host)
    return covers


def verify(site):
    data = ROOT / "_data"
    ratios = yaml.safe_load((data / "article_image_ratios.yml").read_text(encoding="utf-8"))
    config = yaml.safe_load((ROOT / "_config.yml").read_text(encoding="utf-8"))
    site_host = urlsplit(config["url"]).hostname
    covers = small_covers(site_host)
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
    for cover, preview in covers.items():
        if urlsplit(cover).hostname or urlsplit(preview).hostname:
            # Check remote URLs in the rendered markup without fetching them in CI.
            if cover == preview:
                errors.append(f"{cover}: preview and cover use the same URL")
            previews[cover] = (preview, 0)
            continue
        try:
            _, original_bytes = local_image(ROOT, cover)
            preview_size, preview_bytes = local_image(ROOT, preview)
            if preview_size != (800, 450) or preview_bytes >= original_bytes:
                errors.append(f"{cover}: preview must be 800 × 450 and smaller than its cover")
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
                if not any(img.endswith(src) for img in markup.images):
                    errors.append(f"{relative}: ratio has no matching image for {src}")
                try:
                    figure_bytes += local_image(site, src)[1]
                    figures += 1
                except OSError as error:
                    errors.append(f"{relative}: missing figure {src}: {error}")

        if relative != "index.html" and not relative.startswith("blog/"):
            continue
        for src, source in markup.cards:
            cover = image_key(src, site_host)
            if cover not in previews:
                continue
            preview = previews[cover][0]
            if not source or image_key(source, site_host) != preview:
                if source and (urlsplit(cover).hostname or urlsplit(preview).hostname):
                    errors.append(f"{relative}: unexpected preview URL for {cover}")
                # Another page can share the cover without a lighter copy.
                continue
            if not urlsplit(preview).hostname and not (site / unquote(preview).lstrip("/")).is_file():
                errors.append(f"{relative}: missing lighter copy of {cover}")
                continue
            cards += 1
            used_covers.add(cover)

    if not emitted:
        errors.append("No registered article ratios were rendered. Use a full Jekyll build.")
    if not cards:
        errors.append("No listing card rendered an image_small copy.")
    print(f"Figures: {figures} across {len(emitted)} pages, {figure_bytes:,} file bytes covered.")
    print(f"Listing: {cards} card placements using {len(used_covers)} of {len(covers)} lighter covers.")
    print(f"Distinct local previews are {sum(previews[key][1] for key in used_covers):,} bytes lighter.")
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
