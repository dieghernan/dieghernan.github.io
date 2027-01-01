---
series:
  - id: chulapa-and-jekyll
    order: 1
title: >-
  <strong>Leaflet</strong>, <strong>R</strong>, Markdown,
  <strong>Jekyll</strong> and GitHub
excerpt: "Get a Leaflet map made in R onto a Jekyll site in six steps."
subtitle: Make it work in 6 steps - a short tutorial
tags:
  - leaflet
  - jekyll
  - maps
  - html
  - rspatial
  - rstats
  - r-bloggers
header_image: https://dieghernan.github.io/assets/img/blog/20190520_imgpost.webp
header_image_alt: >-
  Street map of central Auckland with a blue location marker near the
  university.
header_image_width: 504
header_image_height: 504
leafletmap: true
leaflet_extras: false
always_allow_html: yes
last_modified_at: 2021-05-30
output:
  md_document:
    variant: gfm
    preserve_yaml: true
social_image_width: 504
social_image_height: 504
social_image_type: "image/webp"
social_image_alt: "Street map of central Auckland with a blue location marker near the university."
description: >-
  Get a Leaflet map made in R onto a Jekyll site in six steps.
---

Recently, I have been struggling when trying to embed a
[leaflet](https://rstudio.github.io/leaflet) map created with
**RStudio** on my blog, hosted on GitHub via
[Jekyll](https://jekyllrb.com) (**Spoiler**: [I succeeded
<i class="bi bi-hand-thumbs-up" aria-hidden="true"></i>](https://dieghernan.github.io/201905_Where-in-the-world/)).
In my case, I use the [<span
class="chulapa">Chulapa</span>](https://dieghernan.github.io/chulapa/)
remote theme that I created.

**Index**

1. The generated ToC will be an ordered list
{:toc}

Ready? Let’s go!

### The GitHub/Jekyll part

The first step is to install the required libraries on your GitHub
page. As Jekyll basically transforms Markdown into HTML, this step
is a matter of **what to include** and **where** in your own repository.

#### 1. What to include

This part is not really hard. When looking at the source code of the
[Leaflet for R](https://rstudio.github.io/leaflet/) site, you can see this
chunk:

```html
<head>
  <!--code-->

  <script src="libs/jquery/jquery.min.js"></script>
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <link href="libs/bootstrap/css/flatly.min.css" rel="stylesheet" />
  <script src="libs/bootstrap/js/bootstrap.min.js"></script>
  <script src="libs/bootstrap/shim/html5shiv.min.js"></script>

  ...
  <!--more libraries-->
  ...

  <link href="libs/rstudio_leaflet/rstudio_leaflet.css" rel="stylesheet" />
  <script src="libs/leaflet-binding/leaflet.js"></script>

  <!--code-->
</head>
```

So now we have it! The only thing to remember is that we need to load
the libraries from the **leaflet** server
(`https://rstudio.github.io/leaflet`), meaning that we have to prepend
that URL to the libraries in our installation:

```html
<script src="https://rstudio.github.io/leaflet/libs/jquery/jquery.min.js"></script>
<meta name="viewport" content="width=device-width, initial-scale=1" />
<link
  href="https://rstudio.github.io/leaflet/libs/bootstrap/css/flatly.min.css"
  rel="stylesheet"
/>

...
<!--more libraries-->
...

<link
  href="https://rstudio.github.io/leaflet/libs/rstudio_leaflet/rstudio_leaflet.css"
  rel="stylesheet"
/>
<script src="https://rstudio.github.io/leaflet/libs/leaflet-binding/leaflet.js"></script>
```

You can have a look at my implementation in
[`./_includes/leaflet.html`](https://github.com/dieghernan/dieghernan.github.io/blob/master/_includes/leaflet.html).

#### 2. Where to include

This is a little more complicated, depending on the structure of your
Jekyll template. The code chunk should be included in the `<head>`
section of your page, so you would need to find where to put it. In the
case of <span class="chulapa">Chulapa</span> it is on
[`./_includes/custom/custom_head_before_css.html`](https://github.com/dieghernan/dieghernan.github.io/blob/master/_includes/custom/custom_head_before_css.html).

So now you just have to paste the code that you got in step 1 into the
`<head>`.

<div role="note" aria-label="Tip" class="callout-tip" markdown="1" id="pro-tip">
For a better performance of the
site, include these libraries only when you need them. In my case, I added
a custom variable in my YAML front matter for those posts with a leaflet
map, `leafletmap: true`. Go to step 4 for a working example.
</div>

### The RStudio part

#### 3. Creating the leaflet map

Now it’s time to create a leaflet map with **RStudio**. I will keep it
simple for this post, so I took the first example provided in [Leaflet
for R - Introduction](https://rstudio.github.io/leaflet/).

```r
library(leaflet)

m <- leaflet() %>%
  addTiles() %>%  # Add default OpenStreetMap map tiles
  addMarkers(lng=174.768, lat=-36.852, popup="The birthplace of R")
m  # Print the map
```

It is assumed that you are [creating a post with
**RStudio**](https://rmarkdown.rstudio.com/authoring_quick_tour.html#rendering_output),
so the code presented above should be embedded in an `.Rmd` file.

<div id="step4"><span id="4-set-up-the-yaml-front-matter-"></span></div>

#### 4. Set up the YAML front matter

Before knitting your `.Rmd`, you have to set up the [YAML front
matter](https://bookdown.org/yihui/rmarkdown/markdown-document.html).
Here it is **essential** to set up the option `always_allow_html: yes`,
as well as `output: github_document`. As an example, this post was
created with this front matter:

```yaml
---
title: Leaflet, <strong>R</strong>, Markdown, Jekyll and GitHub
subtitle: Make it work in 6 steps - a short tutorial
tags: [R, leaflet, Jekyll, html, maps]
header_img: https://dieghernan.github.io/assets/figs/20190520_imgpost.webp
leafletmap: true
always_allow_html: yes
last_modified_at: 2021-05-30
output:
  md_document:
    variant: gfm
    preserve_yaml: true
---
```

We are almost there! Now “Knit” your code and get the corresponding
`.md` file.

### The Markdown part

#### ~~5. Modifying the `.md` file~~

<div role="note" aria-label="Note" class="callout-note" markdown="1">

**Update**: This is no longer needed. I have kept it here for reference.
You can skip to the next section.

</div>

Have a look at the `.md` code that you have just created. Although not
displayed in the preview, you can see in the file itself a chunk that
looks like this:

```html
<script type="application/json" data-for="7ab57412f7b1df4d5773">
  {"x":{"options":
    ...
    "jsHooks":[]}
</script>
```

Actually that chunk is your leaflet map, created with **RStudio**. You
can’t see it now because you are previewing a `markdown` file in your
local PC, and the libraries installed in step 1 are installed on GitHub,
but we will solve that later.

Now you just need to paste this piece of code before that chunk:

```html
<!--html_preserve-->
<div id="htmlwidget-7ab57412f7b1df4d5773" style="width:100%;height:216px;" class="leaflet html-widget"></div>
  <script type="application/json" data-for="htmlwidget-7ab57412f7b1df4d5773">
  ...
```

<div role="note" aria-label="Warning" class="callout-warning" markdown="1">
Be sure that the
widget id (`7ab57412f7b1df4d5773` in the example) is the same in the
`<div>` and in the `<script>` part. If not, your map would not load.
</div>

The `style="width:100%; height:216px;"` part controls the actual size of
the leaflet widget. In this case, the map will adapt to the width of
the page with a fixed height of 216px. I put [some examples](https://dieghernan.github.io/201905_Leaflet_R_Jekyll/#extra) of
different size options at the end of the post so you can have a look and see
which one is more suitable for your needs.

#### 6. Publish your post

Now you just have to publish your post as usual! If everything has been
properly set, when Jekyll builds your post it will include the
libraries in the header and make the magic happen, just like this:

<div id="htmlwidget-60e5339b540855d29db4" style="width:672px;height:480px;" class="leaflet html-widget"></div>
<script type="application/json" data-for="htmlwidget-60e5339b540855d29db4">{"x":{"options":{"crs":{"crsClass":"L.CRS.EPSG3857","code":null,"proj4def":null,"projectedBounds":null,"options":{}}},"calls":[{"method":"addTiles","args":["//{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",null,null,{"minZoom":0,"maxZoom":18,"tileSize":256,"subdomains":"abc","errorTileUrl":"","tms":false,"noWrap":false,"zoomOffset":0,"zoomReverse":false,"opacity":1,"zIndex":1,"detectRetina":false,"attribution":"&copy; <a href=\"http://openstreetmap.org\">OpenStreetMap<\/a> contributors, <a href=\"http://creativecommons.org/licenses/by-sa/2.0/\">CC-BY-SA<\/a>"}]},{"method":"addMarkers","args":[-36.852,174.768,null,null,null,{"interactive":true,"draggable":false,"keyboard":true,"title":"","alt":"","zIndexOffset":0,"opacity":1,"riseOnHover":false,"riseOffset":250},"The birthplace of R",null,null,null,null,{"interactive":false,"permanent":false,"direction":"auto","opacity":1,"offset":[0,0],"textsize":"10px","textOnly":false,"className":"","sticky":true},null]}],"limits":{"lat":[-36.852,-36.852],"lng":[174.768,174.768]}},"evals":[],"jsHooks":[]}</script>

<div role="note" aria-label="Warning" class="callout-warning mt-7" markdown="1">
Have you checked the YAML front matter of your `.md` file? Have another look,
especially if you have followed my [tip](https://dieghernan.github.io/201905_Leaflet_R_Jekyll//#pro-tip).
</div>

<div id="extra"><span id="gallery-size-of-a-leaflet-map-"></span></div>

### Gallery: size of a leaflet map

For a complete understanding of this section, it is
recommended to access it on multiple devices, so you can see the
different behavior on different screens. Google Chrome allows you to
simulate different devices [(more info
here)](https://developers.google.com/web/tools/chrome-devtools/device-mode/).
{: .callout-caution role="note" aria-label="Note"}


#### Fixed size

With these examples, you can see how to control the absolute size of the
leaflet map. The disadvantage of this method is that the size would be
fixed for all the devices, so maps sized for smartphones or tablets
wouldn’t look as nice on laptops, and vice versa.

##### Example 1: 672x480px

Fixed size in pixels. The default on my machine:

```r
leaflet(options = leafletOptions(minZoom = 1.25, maxZoom = 8)) %>%
  addTiles() %>%
  setMaxBounds(-200, -90, 200, 90) %>%
  setView(-3.56948, 40.49181, zoom = 3)
```

<div id="htmlwidget-0e60ff221279290607a4" style="width:672px;height:480px;" class="leaflet html-widget"></div>
<script type="application/json" data-for="htmlwidget-0e60ff221279290607a4">{"x":{"options":{"minZoom":1.25,"maxZoom":8,"crs":{"crsClass":"L.CRS.EPSG3857","code":null,"proj4def":null,"projectedBounds":null,"options":{}}},"calls":[{"method":"addTiles","args":["//{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",null,null,{"minZoom":0,"maxZoom":18,"tileSize":256,"subdomains":"abc","errorTileUrl":"","tms":false,"noWrap":false,"zoomOffset":0,"zoomReverse":false,"opacity":1,"zIndex":1,"detectRetina":false,"attribution":"&copy; <a href=\"http://openstreetmap.org\">OpenStreetMap<\/a> contributors, <a href=\"http://creativecommons.org/licenses/by-sa/2.0/\">CC-BY-SA<\/a>"}]},{"method":"setMaxBounds","args":[-90,-200,90,200]}],"setView":[[40.49181,-3.56948],3,[]]},"evals":[],"jsHooks":[]}</script>

##### Example 2: 200x300px

Let’s go narrow and long with `html "width:200px;height:300px;"`:

```r
leaflet(
  options = leafletOptions(minZoom = 1.25, maxZoom = 8),
  width = "200px", height = "300px"
) %>%
  addTiles() %>%
  setMaxBounds(-200, -90, 200, 90) %>%
  setView(-3.56948, 40.49181, zoom = 3)
```

<div id="htmlwidget-fb456eae6cf883f81850" style="width:200px;height:300px;" class="leaflet html-widget"></div>
<script type="application/json" data-for="htmlwidget-fb456eae6cf883f81850">{"x":{"options":{"minZoom":1.25,"maxZoom":8,"crs":{"crsClass":"L.CRS.EPSG3857","code":null,"proj4def":null,"projectedBounds":null,"options":{}}},"calls":[{"method":"addTiles","args":["//{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",null,null,{"minZoom":0,"maxZoom":18,"tileSize":256,"subdomains":"abc","errorTileUrl":"","tms":false,"noWrap":false,"zoomOffset":0,"zoomReverse":false,"opacity":1,"zIndex":1,"detectRetina":false,"attribution":"&copy; <a href=\"http://openstreetmap.org\">OpenStreetMap<\/a> contributors, <a href=\"http://creativecommons.org/licenses/by-sa/2.0/\">CC-BY-SA<\/a>"}]},{"method":"setMaxBounds","args":[-90,-200,90,200]}],"setView":[[40.49181,-3.56948],3,[]]},"evals":[],"jsHooks":[]}</script>

#### Responsive size

**Recommended option.** These maps will adapt to the width of your
screen, no matter what device you are using.

##### Example 3: 100% width

```r
leaflet(
  options = leafletOptions(minZoom = 1.25, maxZoom = 8),
  width = "100%"
) %>%
  addTiles() %>%
  setMaxBounds(-200, -90, 200, 90) %>%
  setView(-3.56948, 40.49181, zoom = 3)
```

<div id="htmlwidget-d72518ef7cb92abb839a" style="width:100%;height:480px;" class="leaflet html-widget"></div>
<script type="application/json" data-for="htmlwidget-d72518ef7cb92abb839a">{"x":{"options":{"minZoom":1.25,"maxZoom":8,"crs":{"crsClass":"L.CRS.EPSG3857","code":null,"proj4def":null,"projectedBounds":null,"options":{}}},"calls":[{"method":"addTiles","args":["//{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",null,null,{"minZoom":0,"maxZoom":18,"tileSize":256,"subdomains":"abc","errorTileUrl":"","tms":false,"noWrap":false,"zoomOffset":0,"zoomReverse":false,"opacity":1,"zIndex":1,"detectRetina":false,"attribution":"&copy; <a href=\"http://openstreetmap.org\">OpenStreetMap<\/a> contributors, <a href=\"http://creativecommons.org/licenses/by-sa/2.0/\">CC-BY-SA<\/a>"}]},{"method":"setMaxBounds","args":[-90,-200,90,200]}],"setView":[[40.49181,-3.56948],3,[]]},"evals":[],"jsHooks":[]}</script>
