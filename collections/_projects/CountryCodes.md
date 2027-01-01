---
title: Country codes & organizations
subtitle: A database with geocodes
excerpt: Country and territory codes under different standards, with membership in international organizations.
tags:
  - dataset
  - csv
  - rstats
  - project
header_image: https://dieghernan.github.io/assets/img/misc/countrycodes.png
header_image_alt: >-
  Illustration of the Country codes and international organizations project.
header_image_width: 480
header_image_height: 480
permalink: /projects/Country-Codes-and-International-Organizations/
redirect_from:
  - /projects/countrycodes/
date: 2019-04-11
project_links:
  - url: https://github.com/dieghernan/Country-Codes-and-International-Organizations
    icon: bi bi-github
    label: See on GitHub
show_toc: true
social_image_width: 480
social_image_height: 480
social_image_type: "image/png"
social_image_alt: "Illustration of the Country codes and international organizations project."
description: >-
  Country and territory codes under different standards, with membership in
  international organizations.
show_sidetoc: true
---

Complete database of countries and territories, their different country codes
under common standards (ISO-3166, GEC _(formerly FIPS)_, M49 (_UN_), STANAG
(_NATO_), NUTS (_EU_), etc.) and their membership in different international
organizations.

<sup>_Note that blanks are presented as_ `""` _instead of_ `NA` _since ISO-3166-ALPHA 2 for Namibia is_ **NA**.</sup>

**[Vignette: Using country codes](https://dieghernan.github.io/201904_Using-CountryCodes/)**

## A. Country codes `.csv`

Main `.csv` file
[(link)](https://github.com/dieghernan/Country-Codes-and-International-Organizations/tree/master/outputs/Countrycodes.csv)
containing:

- Country and regional codes
- Currency, dependency status and sovereignty information
- Names in English and Spanish as provided by [Unicode CLDR](https://cldr.unicode.org/translation/displaynames/countryregion-territory-names)
- Additional information (demographics, capital, area, etc.)

### Codes included

| Field             | Description                           | Source              | Notes                                                                                                           |
| ----------------- | ------------------------------------- | ------------------- | --------------------------------------------------------------------------------------------------------------- |
| `ISO_3166_1`      | ISO 3166-1 numeric                    | Wikipedia           |
| `ISO_3166_2`      | ISO 3166-1 alpha-2                    | Wikipedia           |
| `ISO_3166_3`      | ISO 3166-1 alpha-3                    | Wikipedia           |
| `FIPS_GEC`        | Geopolitical Entities and Codes (GEC) | CIA World Factbook  | Formerly FIPS 1PUB 10-4 (historical CIA reference) |
| `STANAG`          | STANAG 1059 Country Codes             | CIA World Factbook  | Used by NATO                                                                                                    |
| `M49`             | UN Country Code                       | UN Stats            |
| `NUTS`            | NUTS 0 code                           | Wikipedia           | Used by EU                                                                                                      |
| `geonameId`       | geonameId                             | geonames            |
| `continentcode`   | geonames Continent Code               | geonames            |
| `regioncode`      | UN Regional Code                      | UN Stats            |
| `interregioncode` | Interregional Code                    | UN Stats            |
| `subregioncode`   | Subregion Code                        | UN Stats            |
| `ISO_3166_3.sov`  | Sovereign code                        | Wikipedia, Statoids | If non-independent                                                                                              |

### Other information included

- Currency
- Dependency status
- Names in English and Spanish for countries, continents, regions and capitals
- Population, area (km<sup>2</sup>) and developed region

## B. International organizations `.csv`

A single `.csv` file
[(link)](https://github.com/dieghernan/Country-Codes-and-International-Organizations/tree/master/outputs/CountrycodesOrgs.csv)
describing the membership status of each country across 186 international
organizations.

| Field        | Description                      |
| ------------ | -------------------------------- |
| `ISO_3166_2` | Matches Countrycodes `.csv` |
| `ISO_3166_3` | Matches Countrycodes `.csv` |
| `NAME.EN`    | Matches Countrycodes `.csv` |
| `source`     | Main data source                 |
| `org_name`   | Name of the organization         |
| `org_id`     | Abbreviation or internal ID      |
| `org_member` | Membership status                |

## C. Full JSON file `.json`

This `.json` file
[(link)](https://github.com/dieghernan/Country-Codes-and-International-Organizations/tree/master/outputs/Countrycodesfull.json)
combines the previous files:

```json
[
  ...
  {
    "ISO_3166_1": 12,
    "ISO_3166_2": "DZ",
    "ISO_3166_3": "DZA",
    "ISO_Official": true,
    "FIPS_GEC": "AG",
    "STANAG": "DZA",
    "M49": 12,
    "geonameId": 2589581,
    "continentcode": "AF",
    "regioncode": 2,
    "subregioncode": 15,
    "currency": "DZD",
    "independent": true,
    "NAME.EN": "Algeria",
    "CONTINENT.EN": "Africa",
    "REGION.EN": "Africa",
    "SUBREGION.EN": "Northern Africa",
    "CAPITAL.EN": "Algiers",
    "NAME.ES": "Argelia",
    "CONTINENT.ES": "Africa",
    "REGION.ES": "África",
    "SUBREGION.ES": "África septentrional",
    "CAPITAL.ES": "Argel",
    "pop": 34586184,
    "area_km2": 2381740,
    "Developed": "Developing",
    "org_id": ["ABEDA", "ACP", "ADB", "AFDB", "AFESD", "AG", "AL",
    ...
    ],
    "org_member": ["member", null, null, "member", "member", null,
    "member",
    ...
    ]
  },
  ...
]
```

A complementary function (intended to be used in **R**) has been developed:

```r
ISO_memcol = function(df, #Input dataframe
                      orgtosearch #org id
) {
  ind = match(orgtosearch, unlist(df[1, "org_id"]))
  or = lapply(1:nrow(df), function(x)
    unlist(df[x, "org_member"])[ind])
  or = data.frame(matrix(unlist(or)), stringsAsFactors = F)
  names(or) = orgtosearch
  df2 = as.data.frame(cbind(df, or, stringsAsFactors = F))
  return(df2)
}
```

## References

- Central Intelligence Agency. (n.d.). *The world factbook* [Historical
  reference work]. [Archived editions](https://web.archive.org/web/20260203124934/https://www.cia.gov/the-world-factbook/about/archives/)
- GeoNames. (n.d.). *GeoNames geographical database* [Data set].
  <https://www.geonames.org/>
- ISO 3166-1. (n.d.). In *Wikipedia*. <https://en.wikipedia.org/wiki/ISO_3166-1>
- Law, G. (n.d.). *Administrative divisions of countries (Statoids)*.
  <https://www.statoids.com/>
- Nomenclatura de las unidades territoriales estadísticas. (n.d.). In
  *Wikipedia*. [Article](https://es.wikipedia.org/wiki/Nomenclatura_de_las_Unidades_Territoriales_Estad%C3%ADsticas)
- REST Countries. (n.d.). *REST Countries* [Data API].
  <https://restcountries.com/>
- Unicode Consortium. (n.d.). *Unicode Common Locale Data Repository*
  [Archived data]. GitHub. <https://github.com/unicode-cldr>
- United Nations Statistics Division. (n.d.). *Standard country or area codes
  for statistical use (M49)*.
  <https://unstats.un.org/unsd/methodology/m49/overview/>
