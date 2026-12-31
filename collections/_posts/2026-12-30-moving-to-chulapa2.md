---
series:
  - id: chulapa-and-jekyll
    order: 5
title: 'Moving One World to <span class="chulapa">chulapa2</span>'
subtitle: 'A new home for some old maps'
excerpt: >-
  What happens when you try your new Jekyll theme on seven years of blog
  posts? In my case, the series index went missing.
description: >-
  How I moved One World to chulapa2, restored the series index and made
  it easier to explore the maps in older posts.
tags:
  - chulapa
  - chulapa2
  - jekyll
  - bootstrap
  - html
features:
  - icon: bi-palette
    title: 50+ skins
    text: Choose a Bootswatch classic or an original design. Each skin
      comes in light and dark versions.
    url: https://dieghernan.github.io/chulapa2/skins
    link: Browse the skins
  - icon: bi-magic
    title: Auto Themer
    text: Pick a primary color to generate light and dark palettes with
      accessible contrast.
    url: https://dieghernan.github.io/chulapa2/docs/auto-themer
    link: Generate your palette
  - icon: bi-translate
    title: Your language
    text: Labels, search and dates follow each page's language. Choose from
      five languages or add your own.
    url: https://dieghernan.github.io/chulapa2/docs/configuration#interface-language
    link: Set the interface language
  - icon: bi-bootstrap
    title: Bootstrap 6
    text: Use Bootstrap components and color modes without installing
      jQuery or compiling Bootstrap yourself.
    url: https://dieghernan.github.io/chulapa2/skins/demo
    link: See the Bootstrap 6 demo
  - icon: bi-layout-text-window
    title: Page layouts
    text: Build a blog, a landing page or an archive. Add galleries, maps,
      videos and diagrams to your pages.
    url: https://dieghernan.github.io/chulapa2/sink
    link: Explore the components
  - icon: bi-universal-access
    title: Accessible by default
    text: The theme uses semantic HTML and supports keyboard navigation.
      Automated browser tests check contrast in every skin.
    url: https://dieghernan.github.io/chulapa2/docs/accessibility-and-performance
    link: Read about accessibility
header_image: https://images.unsplash.com/photo-1589312339947-891682889502?auto=compress&fm=webp&fit=crop&w=1200&h=630&q=80
header_image_width: 1200
header_image_height: 630
header_image_alt: Red and white light trails from passing cars in front of Madrid's illuminated Metrópolis building at night.
social_image: https://images.unsplash.com/photo-1589312339947-891682889502?auto=compress&fm=webp&fit=crop&w=1200&h=630&q=80
social_image_alt: Red and white light trails from passing cars in front of Madrid's illuminated Metrópolis building at night.
social_image_width: 1200
social_image_height: 630
social_image_type: image/webp
image_small: https://images.unsplash.com/photo-1589312339947-891682889502?auto=compress&fm=webp&fit=crop&w=800&h=450&q=80
---

One World now runs on
[<span class="chulapa">chulapa2</span>](https://dieghernan.github.io/chulapa2/),
my new **Jekyll** theme for blogs, portfolios and personal sites. If you
are reading this on the blog, you are already looking at a live demo.

<section class="my-8" aria-labelledby="features">
  <h2 class="text-center mb-6" id="features">What you get with <span class="chulapa">chulapa2</span></h2>
  <div class="row g-6">
    {%- for feature in page.features %}
    <div class="col-12 sm:col-6">
      <article class="card h-100">
        <div class="card-body">
          <p class="fs-3xl fg-primary mb-3"><i class="bi {{ feature.icon }}" aria-hidden="true"></i></p>
          <h3 class="card-title h5">{{ feature.title }}</h3>
          <p class="card-text">{{ feature.text }}</p>
          {%- if feature.url %}
          <a href="{{ feature.url }}">{{ feature.link }}</a>
          {%- endif %}
        </div>
      </article>
    </div>
    {%- endfor %}
  </div>
</section>

I built <span class="chulapa">chulapa2</span> with
[**Bootstrap 6**](https://blog.getbootstrap.com/2026/10/08/bootstrap-6-alpha/).
On the theme's blog, I explained
[why I skipped Bootstrap 5](https://dieghernan.github.io/chulapa2/blog/2026/12/27/introducing-chulapa2.html)
when I started work on the new theme. Here on One World, I had seven years'
worth of posts to try it out on.

## Where did the other four posts go?

I started this series in 2019 with a post on
[embedding a **Leaflet** map in **Jekyll**](https://dieghernan.github.io/201905_Leaflet_R_Jekyll/).
It took me almost six years to write the
[second post](https://dieghernan.github.io/202502_liquid-group-by/).
With that much time between posts, even the author appreciates a link
to the previous one.

When I switched themes, the series index disappeared. I still had the name
of the series in `_config.yml` and the position of each post in its front
matter. Here is the beginning of the file you are reading:

```yaml
series:
  - id: chulapa-and-jekyll
    order: 5
```

Both themes use the same **Liquid** include to display the index. I just
needed to call it from my
[article layout](https://github.com/dieghernan/dieghernan.github.io/blob/main/_layouts/article.html)
for posts that belong to a series.

{% raw %}
```liquid
{% include snippets/series-chapters.html %}
```
{% endraw %}

There was one catch. Adding this fifth post updates the index on all four
earlier posts. I didn't want my script for sending
[Webmentions](https://dieghernan.github.io/202610_webmentions/) to treat
that as an edit to each article.

So I keep the index outside the part of the page the script checks for
changes. Putting it in the layout also keeps it out of the RSS and Atom
feeds.

## A closer look at the maps

Open [my post on dot density maps](https://dieghernan.github.io/202312_bertin_dots/)
and select the first map. You can now zoom in on Jacques Bertin's map of
France to see how he used dots of different sizes to represent population.
This is especially handy on a phone.

I generate most of the maps on this blog with **R Markdown**. Bertin's map
comes from a book. For images like this one, I went back to the original
posts and added `data-photoswipe="image"` to the links.
<span class="chulapa">chulapa2</span> takes care of the rest.

## Two skins for one blog

I kept the `gitdev` skin for light mode and paired it with `gitdev-dark`
for dark mode. Here is the relevant part of my `_config.yml` without the
font settings:

```yaml
chulapa-skin:
  skin: gitdev
  initial-mode: system

chulapa-skin-dark:
  skin: gitdev-dark
```

On your first visit, the blog follows your device's color scheme.
You can switch modes in the navigation bar. To find a pair of skins for
your own site, try the
[skin gallery](https://dieghernan.github.io/chulapa2/skins).
I particularly like being able to see the same page in different skins
before touching my configuration file.

## Give it a try

If you already use <span class="chulapa">chulapa</span>, take a look at the
[migration guide](https://dieghernan.github.io/chulapa2/docs/migrating-from-chulapa)
I wrote as I moved this blog over. If you are starting from scratch,
you can [create a site](https://dieghernan.github.io/chulapa2/docs/create-a-site)
from your browser.

<span class="chulapa">chulapa2</span> is still in alpha. If you give it a
go, I would love to see what you build with it. And if you come across
an old map on this blog that you can't open, please
[let me know](https://github.com/dieghernan/dieghernan.github.io/issues).

<div role="note" aria-label="Note" class="callout-note" markdown="1">
<p><strong>AI assistance:</strong> I wrote this post with help from
<strong>Codex</strong>, including drafting and editing the text. Codex also
checked the examples against the blog's configuration and layouts.</p>
</div>

<p class="photo-credit mt-5 fst-italic fs-xs fg-secondary">
  Header photo by
  <a class="fg-secondary" href="https://unsplash.com/@mike_swigunski">Mike Swigunski</a>
  on <a class="fg-secondary" href="https://unsplash.com/photos/sXKUNi3eKBQ">Unsplash</a>.
</p>
