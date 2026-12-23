# Write and publish a post

Posts with **R** code are written here as `.Rmd` files. The scripts render
each one to Markdown in `collections/` and its figures to WebP in
`assets/img/`. Write new posts in the `.Rmd` and keep it in sync with the
generated Markdown. When reconciling editorial differences in a published
post, use the published Markdown as the source of truth. If rendering is
out of scope, synchronize safe editorial changes directly in both files.

## In short

1. [Write](#1-write-the-draft) `_Rmd/my-post.Rmd`. Give each figure a label and
   a `fig-alt`, and use one of them as `header_image` and `social_image`.
2. [Render the draft](#2-render-and-preview-it) with
   `Rscript _Rmd/recreate_drafts.R my-post.Rmd` and preview it with
   `bundle exec jekyll serve --drafts`.
3. [Turn it into a post](#3-turn-it-into-a-post): add the date to the name,
   change the image paths and render it with `recreate_all.R`.
4. [Check it](#4-check-it) and [publish it](#5-publish-it) with every file that
   changed.

Rendering converts the figures to WebP, caps their width, makes the light
copies of the cover and updates the front matter. These chunk options change
what it does with a figure:

| Option | Use |
| --- | --- |
| `#\| web_max_width: 1600` | Keep more detail than the usual 1200 px |
| `#\| gallery: true` | Show the figure in the gallery once it is a post |

For the details, see [Light images](#light-images).

## Before you start

Run every command from the repository root. In RStudio or Positron, use
`source()` from an R session started without trailing command-line arguments.
The draft and post scripts then use the file lists at the top of each script.
Set the relevant list to the files you want to render before sourcing it.
From a terminal, pass the filenames to `Rscript` to select them for that run.

| Script | Use |
| --- | --- |
| `recreate_drafts.R` | Render drafts to `collections/_drafts/` |
| `recreate_all.R` | Render published posts to `collections/_posts/` |
| `light_images.R` | Make light copies of the header and social images |
| `render_devto.R` | Convert posts and projects for DEV |
| `renderblog_v2.R` | Functions the other scripts share |

Rendering a post or draft refreshes its figure proportions in
`_data/article_image_ratios.yml`. Jekyll uses them to reserve space for
local figures until they download. To refresh the
proportions from existing Markdown without running the Rmd or rewriting
images, run from the repository root:

```r
source("_Rmd/article_image_ratios.R")
update_article_image_ratios("collections/_posts/2026-12-04-never-trust-a-map.md")
```

The renderer caps generated WebP figures at 1200 px wide, after cropping, and
keeps their proportions. This includes figures hidden with `fig-show: hide`.
For a map with fine detail, set a wider limit in its chunk with
`#| web_max_width: 1600`, or `Inf` to keep the full width. Existing images
linked from Markdown are outside this step.

Rendering stops if R does not use UTF-8, because characters such as `·` would
appear as `<U+00B7>` in the figures and the text. If that happens, unset
`LC_ALL`, `LC_CTYPE` and `LANG` and restart R.

## 1. Write the draft

1. Create `_Rmd/my-post.Rmd`, without a date. Copy the front matter and the
   `setup` chunk from a recent draft or post, with `dpi = 200`. If the plots
   use **showtext**, set `showtext::showtext_opts()` to the same dpi, or their
   text comes out tiny.
2. Point `header_image` and `social_image` to the figure for the cover, named
   after the file and the chunk:
   `https://dieghernan.github.io/assets/img/drafts/my-post-cover-1.webp`.
3. Fill in `excerpt`, `description`, `tags` and `social_image_alt`. To join a
   series, add its `id` and `order`. The series are in `_config.yml`.

Use the [`site-editor` agent](../.github/agents/site-editor.agent.md) with the
[`site-style` skill](../.github/skills/site-style/SKILL.md) when writing or
reviewing a post. The [editorial and publication guide](../.github/skills/site-style/references/publication.md)
covers figure alt text, chunk options and APA 7 references.

## 2. Render and preview it

Set the `drafts` list in `recreate_drafts.R` to include `my-post.Rmd`, then run:

```r
source("_Rmd/recreate_drafts.R")
```

Or render that file from a terminal:

```sh
Rscript _Rmd/recreate_drafts.R my-post.Rmd
```

Start the preview server from a terminal:

```sh
bundle exec jekyll serve --drafts
```

The render script formats the R code with **styler**, makes the light copy
of the cover and updates its dimensions. To format an Rmd on its own, use
`styler::style_file()`. GitHub Pages excludes drafts. Netlify builds include
them.

## 3. Turn it into a post

1. Rename the source with the publication date:

   ```sh
   git mv _Rmd/my-post.Rmd _Rmd/2027-01-15-my-post.Rmd
   ```

2. In the `.Rmd`:
   - Set `dpi = 300`, also in `showtext_opts()` if it has its own value.
   - Change the image paths from `assets/img/drafts/my-post-` to
     `assets/img/blog/2027-01-15-my-post-`.
   - Add the `r-bloggers` tag if the post should reach R-bloggers.
3. Set the `posts` list in `recreate_all.R` to include
   `2027-01-15-my-post.Rmd`, then run:

   ```r
   source("_Rmd/recreate_all.R")
   ```

   Or render that file from a terminal:

   ```sh
   Rscript _Rmd/recreate_all.R 2027-01-15-my-post.Rmd
   ```

4. Delete the draft: `collections/_drafts/my-post.md`, its figures in
   `assets/img/drafts/` and its own render script, if it has one. Remove it
   from the list in `recreate_drafts.R`.

## 4. Check it

- Read the post with `bundle exec jekyll serve`, on a narrow screen too, in
  light and dark mode.
- Check the figures, their alt text and the links.
- Check its card in the blog listing and, in a series, the series panel.
- Run the [repository checks](../README.md#checks).

## 5. Publish it

Commit the `.Rmd`, the Markdown, the new images in `assets/img/blog/` and
`assets/img/cards/` and the deleted draft, then push to `main`. GitHub Actions
deploys the site, updates the search index, notifies IndexNow and sends the
Webmentions.

## 6. Share it

1. For DEV, run `source("_Rmd/render_devto.R")` or
   `Rscript _Rmd/render_devto.R`. It converts every post and
   project, so commit only the new file in `_experiments/devto/` and discard
   the other changes.
2. As copies on R-bloggers, Substack or DEV go live, add their public permalinks
   under `syndication` in both the `.Rmd` and the Markdown, and push again.

## Light images

The header and the listing cards show copies of up to 1200 pixels from
`assets/img/cards/`. The article keeps the full figure. When
`renderblog_v2.R` converts a cover to WebP, it makes a copy if the image is
wider than 1200 pixels or larger than 60 kB, points the front matter to it and
refreshes it on later renders.

Every post, but not a draft, also gets its cover cropped to 16:9 in
`assets/img/cards/series/`, which the Series page uses too. Commit it with the
other images. The renderer names that crop as `image_small` in the front matter
when it saves at least a quarter of the cover, so listings, the search and the
header on phones load it. Projects that show the cover as a large header photo
leave it out.

For a page without an `.Rmd`, such as a project, run:

```r
source("_Rmd/light_images.R")
light_front_matter("collections/_projects/my-project.md")
```

Or run it from a terminal:

```sh
Rscript _Rmd/light_images.R collections/_projects/my-project.md
```

To feature a figure in the gallery, add `#| gallery: true` to its chunk.
Rendering the post, but not the draft, copies it to `assets/img/feat/`, writes
its `fig-alt` in `_pages/gallery.md` and makes the 800 px copy that the gallery
shows. To take it out, remove the option, both images, its text in
`_pages/gallery.md` and its line in `_data/gallery_previews.yml`.

Images on other sites need a manual step, described in the script's header.
