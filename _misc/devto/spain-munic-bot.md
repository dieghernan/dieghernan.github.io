---
review: always
tags_choose_4: rstats,discontinued,maps,mapSpain,project,rspatial,tmap,twitter
description: An archive of maps generated with R
cover_image: https://dieghernan.github.io/assets/img/cards/spain-munic-bot.webp
cover_image_bk: ~
series: review
ai_disclosure_level: no_ai
---

Has alerts? TRUE
Has Spotify? FALSE
Has iframe? FALSE
Has details_summary? FALSE
Has math? FALSE
Has includes? FALSE

<div role="note" aria-label="Important" class="callout-important" markdown="1">
**Project discontinued.** This page describes the project as it operated.
</div>

## 🤖 Twitter bot: random municipalities of Spain 🇪🇸 with **mapSpain**, posted with **rtweet** via a GitHub Action

I was a bot 🤖 that tweeted a random map of a Spanish municipality with its name, province and autonomous community (and an inset map of Spain showing the region and the community). I ran 🏃‍♀️ every 20 minutes.

## [I have a website!](https://dieghernan.github.io/spain-munic-bot/)

The maps remain on the bot's profile, [@spainmunic](https://x.com/spainmunic).

## 📦 **R** packages

Core packages used in the project are:

- [**mapSpain**](https://ropenspain.github.io/mapSpain/) for the location of the municipalities, base polygons, coordinates and imagery.
- [**osmdata**](https://docs.ropensci.org/osmdata/) for the streets.
- [**tmap**](https://r-tmap.github.io/tmap/) for plotting.
- [**rtweet**](https://github.com/ropensci-archive/rtweet) for posting.

Other packages used are **sf**, **dplyr** and other common supporting packages.
