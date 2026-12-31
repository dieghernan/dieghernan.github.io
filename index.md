---
title: "One World"
subtitle: "R packages, spatial data, maps and open-source projects"
header_type: hero
header_image: /assets/img/site/banner.png
header_image_width: 799
header_image_height: 429
excerpt: A personal portfolio and blog by dieghernan.
description: "R packages, spatial data, maps and open-source projects by dieghernan."
social_image: /assets/img/site/social-preview.jpg
social_image_alt: One World. R packages, maps and open-source projects by dieghernan,
  with a raster map in magenta, orange, yellow and turquoise.
social_image_width: 1200
social_image_height: 630
social_image_type: image/jpeg
seo_title: "One World: R packages, maps and open-source projects"
social_title: "One World: R packages, maps and open-source projects"
show_newsletter: true
---

## <a href="./blog" class="fg-body text-decoration-none">Recent posts</a>
{: .mb-12 }

<div class="blog-listing-cards">
  {% include custom/listing-cards.html documents=site.posts limit=3 priority=true %}
</div>

<div class="text-end">
  <a href="./blog/" class="btn btn-outline theme-primary border-0">Blog <i class="bi bi-chevron-right" aria-hidden="true"></i><span class="visually-hidden">Go</span></a>
</div>

* * *
{: .my-12 .opacity-100 }

## <a href="./projects" class="fg-body text-decoration-none">Projects</a>
{: .mb-12 }

{% assign alldocs = site.documents |
                          where_exp: "item", "item.collection == 'projects'" | sort: date | reverse %}

<div class="blog-listing-cards">
  {% include custom/listing-cards.html documents=alldocs limit=3 %}
</div>

<div class="text-end">
  <a href="./projects" class="btn btn-outline theme-primary border-0">More projects <i class="bi bi-chevron-right" aria-hidden="true"></i><span class="visually-hidden">Go</span></a>
</div>

{% include custom/kofi.html %}

<!-- Verification -->

<a href="https://github.com/dieghernan" rel="me" class="d-none">github.com/dieghernan</a>
<a rel="me" href="https://fosstodon.org/@dhernangomez" class="d-none">Mastodon Verification</a>
<a rel="me" href="https://web.brid.gy/r/https://dieghernan.github.io/" class="d-none">Bridgy Fed Verification</a>
<a rel="me" href="https://fed.brid.gy/r/https://dieghernan.github.io/" class="d-none">Bridgy Fed Profile Verification</a>
<a rel="me" href="https://gravatar.com/dieghernan" class="d-none">gravatar Verification</a>
<a rel="me" href="https://bsky.brid.gy/ap/did:plc:u6qwdnceaaq3us43vpvrcve4" class="d-none">Bridgy Mastodon Verification</a>

