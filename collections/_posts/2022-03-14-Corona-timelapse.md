---
title: Corona timelapse
citation:
  author:
    name:
      given: Rodrigo
      family: Hernangómez
excerpt: "Follow how COVID-19 travel restrictions changed over time for travelers from Germany."
subtitle: Travel restrictions amidst the COVID crisis across time - a German perspective
tags:
  - discontinued
  - COVID19
  - maps
  - leaflet
  - python
  - rstats
  - project
  - guest-author
header_image: https://dieghernan.github.io/assets/img/cards/2022-03-14-corona-timelapse.webp
header_image_alt: >-
  Map of global COVID-19 risk classifications from the Robert Koch Institute
  on April 16, 2021. Countries are colored by risk status, with Germany
  highlighted in blue.
header_image_width: 1000
header_image_height: 1000
social_image_width: 1000
social_image_height: 1000
social_image_type: image/webp
social_image_alt: "Map of global COVID-19 risk classifications from the Robert Koch Institute on April 16, 2021. Countries are colored by risk status, with Germany highlighted in blue."
date: 2022-03-14
last_modified_at: 2026-10-07
project_links:
  - url: https://dieghernan.github.io/corona-atlas.de/en
    icon: bi bi-box-arrow-up-right
    label: Visit the website
author:
  name: "Rodrigo Hernangómez"
  url: https://uselessness.science
  avatar: "https://github.com/rodrihgh.png"
  bio: "PhD student in Electrical Engineering. Fascinated by the interplay between beauty and math."
  location: Berlin, Germany
  links:
    - url: https://uselessness.science
      icon: bi bi-box-arrow-up-right
      label: Personal website
    - label: "LinkedIn"
      icon: "bi bi-linkedin"
      url: "https://www.linkedin.com/in/rodrigohgh/"
    - label: "Twitter/X"
      icon: "bi bi-twitter-x"
      url: "https://twitter.com/rodrihgh"
    - label: "GitHub"
      icon: "bi bi-github"
      url: "https://github.com/rodrihgh"
    - url: https://orcid.org/0000-0002-1284-4951
      icon: icon-orcid
      label: ORCID
output:
  md_document:
    variant: gfm
    preserve_yaml: true
description: >-
  Follow how COVID-19 travel restrictions changed over time for travelers from
  Germany.
show_sidetoc: false
---

<div role="note" aria-label="Important" class="callout-important" markdown="1">
**Project discontinued.** This post reflects the situation in March 2022 and
is preserved as a historical account, not current travel information.
</div>

![Animated map tracking the spread of COVID-19 over time.](https://dieghernan.github.io/corona-atlas.de/assets/img/corona_atlas_timelapse.gif)

In April 2021, my brother Diego and I saw
the need for a friendly and automated interface to the meticulous and ever-changing restrictions that the German authorities imposed on travel abroad amid the COVID crisis.

Despite the drastic variations in this regard that most foreign countries have experienced during the last year, the mild character of the currently predominant Omicron variant has finally led Germany to lift all
COVID-related obstacles to international travel. The long-awaited contemplation of an all-green world map has filled us with joy, but, to be honest, it has also rendered [our website][corona-atlas] quite boring, no matter how many languages we have translated it into (6 as of now 🇩🇪 🇬🇧 🇪🇸 🇫🇷 🇵🇱 🇹🇷).

To compensate for this, we have put all the pieces together to produce a chronology of the COVID crisis through the lenses of the [Robert Koch Institut (RKI)](https://rki.de/risikogebiete), the German entity that was responsible for COVID risk assessment of international areas. Most of the effort was already made, since we have been scraping RKI's information (via [scrapy](https://scrapy.org/)) for almost one year. To complete the puzzle, we only needed to apply our method to the old risk assessment reports that had been issued before we started the project. That is, we have just combined our already developed scraping muscle with the
[Archive.org Wayback Machine](https://archive.org/web/) as provided by
[Evan Sangaline](https://sangaline.com/post/wayback-machine-scraper/), and we have of course worked around the inconsistencies of
German bureaucracy.

After all, we hope that [corona-atlas] remains boring and that our world map remains green. Now it is finally time for quite some **Wanderlust**!

## References

- Sangaline, E. (2017, April 5). Internet archaeology: Scraping time series
  data from Archive.org. *sangaline.com*.
  <https://sangaline.com/post/wayback-machine-scraper/>

## Links

- [Read more on this site](https://dieghernan.github.io/projects/corona-atlas/)
- [Project's Website][corona-atlas]
- [Project's Repository](https://github.com/dieghernan/corona-atlas.de)

[corona-atlas]: https://dieghernan.github.io/corona-atlas.de/en
