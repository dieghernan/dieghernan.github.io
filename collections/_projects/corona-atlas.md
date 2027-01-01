---
title: Corona Atlas
subtitle: Historical international COVID-19 risk areas designated by German authorities
excerpt: Historical interactive map of international COVID-19 risk areas, based on assessments by the German authorities during the project’s operation.
tags:
  - discontinued
  - COVID19
  - maps
  - leaflet
  - python
  - giscoR
  - javascript
  - rspatial
  - rstats
  - project
header_image: https://dieghernan.github.io/assets/img/cards/og_corona_atlas.webp
header_image_alt: >-
  Historical map of international COVID-19 risk areas designated by German
  authorities.
header_image_width: 815
header_image_height: 486
date: 2021-04-30
last_modified_at: 2026-10-07
permalink: /projects/corona-atlas/
project_links:
  - url: https://dieghernan.github.io/corona-atlas.de/
    icon: bi bi-box-arrow-up-right
    label: Visit the website
  - url: https://github.com/dieghernan/corona-atlas.de
    icon: bi bi-github
    label: See on GitHub
social_image_alt: "Historical map of international COVID-19 risk areas designated by German authorities."
description: >-
  Historical interactive map of international COVID-19 risk areas, based on
  assessments by the German authorities during the project’s operation.
---

<div role="note" aria-label="Important" class="callout-important" markdown="1">
**Project discontinued.** This page describes the project as it operated.
</div>

<img src="https://dieghernan.github.io/corona-atlas.de/assets/img/corona-atlas-icon.png" alt="Corona Atlas logo" style="width: 25%;">

Visit <https://dieghernan.github.io/corona-atlas.de/>

Interactive map of the international COVID-19 risk areas as designated by the German authorities.

During the project, data was updated periodically from the website of the [Robert Koch Institute](https://www.rki.de/DE/Content/InfAZ/N/Neuartiges_Coronavirus/Risikogebiete_neu.html).

Data scraping is performed in **Python** with
[**scrapy**](https://scrapy.org/).
The scraper also uses
[**pandas**](https://pandas.pydata.org/) and
[**pycountry**](https://pypi.org/project/pycountry/).

For the prototype version, map visualization was created with **R** and
generated via [**rmarkdown**](https://rmarkdown.rstudio.com/) using
[**leaflet**](http://rstudio.github.io/leaflet/),
[**giscoR**](https://dieghernan.github.io/giscoR/) and some packages included in
the [tidyverse](https://www.tidyverse.org/).
For the deployment, map logic has moved to JavaScript to support multiple languages.

[Read more in this post](https://dieghernan.github.io/202203_Corona-timelapse/)
