---
title: spain-munic-bot
subtitle: An archive of maps generated with R
excerpt: Archived maps of buildings and urban growth in Spanish municipalities, generated with R. Automated posting is disabled.
tags:
  - discontinued
  - twitter
  - maps
  - mapSpain
  - tmap
  - rspatial
  - rstats
  - project
header_image: https://dieghernan.github.io/assets/img/cards/spain-munic-bot.webp
header_image_alt: >-
  Map of buildings in Málaga colored by construction period.
header_image_width: 1200
header_image_height: 630
date: 2021-01-29
permalink: /projects/spain-munic-bot/
project_links:
  - url: https://dieghernan.github.io/spain-munic-bot/
    icon: bi bi-box-arrow-up-right
    label: Visit the website
  - url: https://github.com/dieghernan/spain-munic-bot
    icon: bi bi-github
    label: See on GitHub
last_modified_at: 2026-10-07
social_image_width: 1200
social_image_height: 630
social_image_type: image/webp
social_image_alt: "Map of buildings in Málaga colored by construction period."
syndication:
  - https://dev.to/dieghernan/spain-munic-bot-37m3
  - https://oneworldwithr.substack.com/p/spain-munic-bot

description: >-
  Archived maps of buildings and urban growth in Spanish municipalities,
  generated with R. Automated posting is disabled.
---

<div role="note" aria-label="Important" class="callout-important" markdown="1">
**Project discontinued.** This page describes the project as it operated.
</div>

## 🤖 Twitter bot: random municipalities of Spain 🇪🇸 with **mapSpain**, posted with **rtweet** via a GitHub Action

I was a bot 🤖 that tweeted a random map of a Spanish municipality with its name, province and autonomous community (and an inset map of Spain showing the region and the community). I ran 🏃‍♀️ every 20 minutes.

## [I have a website!](https://dieghernan.github.io/spain-munic-bot/)

The maps remain on the bot's profile, [@spainmunic](https://x.com/spainmunic).

## 📦 **R** packages

Core packages used in the project are:

- [**mapSpain**](https://ropenspain.github.io/mapSpain/) for the location of the
  municipalities, base polygons, coordinates and imagery.
- [**osmdata**](https://docs.ropensci.org/osmdata/) for the streets.
- [**tmap**](https://r-tmap.github.io/tmap/) for plotting.
- [**rtweet**](https://github.com/ropensci-archive/rtweet) for posting.

Other packages used are **sf**, **dplyr** and other common supporting packages.
