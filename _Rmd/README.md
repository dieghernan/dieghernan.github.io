# Write and publish a post

Posts with **R** code are written here as `.Rmd` files. The scripts render
each one to Markdown in `collections/` and its figures to WebP in
`assets/img/`. Edit the `.Rmd`, not the generated Markdown.

Run every command from the repository root. In RStudio or Positron, use
`source()` with the same script instead of `Rscript`.

| Script | Use |
| --- | --- |
| `recreate_drafts.R` | Render drafts to `collections/_drafts/` |
| `recreate_all.R` | Render published posts to `collections/_posts/` |
| `light_images.R` | Make light copies of the header and social images |
| `render_devto.R` | Convert posts and projects for DEV |
| `renderblog_v2.R` | Functions the other scripts share |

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

## 2. Render and preview it

```sh
Rscript _Rmd/recreate_drafts.R my-post.Rmd
bundle exec jekyll serve --drafts
```

The script also formats the code, makes the light copy of the cover and
updates its dimensions. GitHub Pages leaves drafts out, but the Netlify
previews include them.

## 3. Turn it into a post

1. Rename the source with the publication date:

   ```sh
   git mv _Rmd/my-post.Rmd _Rmd/2027-01-15-my-post.Rmd
   ```

2. In the `.Rmd`:
   - Set `dpi = 300`, also in `showtext_opts()` if it has its own value.
   - Change the image paths from `assets/img/drafts/my-post-` to
     `assets/img/blog/2027-01-15-my-post-`.
   - Add the `r_bloggers` tag if the post should reach R-bloggers.
3. Render it:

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

1. For DEV, run `Rscript _Rmd/render_devto.R`. It converts every post and
   project, so commit only the new file in `_experiments/devto/` and discard
   the other changes.
2. When the copies on R-bloggers, Substack and DEV are live, add their URLs
   under `syndication` in both the `.Rmd` and the Markdown, and push again.

## Light images

The header and the listing cards show copies of up to 1200 pixels from
`assets/img/cards/`. The article keeps the full figure. When
`renderblog_v2.R` converts a cover to WebP, it makes a copy if the image is
wider than 1200 pixels or larger than 60 kB, points the front matter to it and
refreshes it on later renders.

For a page without an `.Rmd`, such as a project, run:

```sh
Rscript _Rmd/light_images.R collections/_projects/my-project.md
```

Images on other sites need a manual step, described in the script's header.
