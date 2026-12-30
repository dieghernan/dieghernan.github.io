---
review: always
tags_choose_4: rstats,chulapa,html,indieweb,jekyll,webmentions
description: Bringing mentions, likes and reposts back to the blog
cover_image: https://dieghernan.github.io/assets/img/cards/202610-webmentions-header.webp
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

Conversations about a blog post often happen somewhere else. Someone shares a link, replies on their own site or reacts to a post on social media. I wanted to bring some of that activity back here.

This implementation was directly inspired by **Matt Hobbs's** article, [Implementing Webmentions on this blog](https://nooshu.com/blog/2019/11/18/implementing-webmentions/), published on **Nooshu**.

I liked its simple presentation: links to mentions and replies, followed by small groups of avatars for likes and reposts. So I added a similar section to this blog, using the typography, colors and buttons from [<span class="chulapa">Chulapa</span>](https://dieghernan.github.io/chulapa).

## How it works

A [Webmention](https://www.w3.org/TR/webmention/) is a notification that one page links to another. If you write about one of my posts on your own site, you can send its URL so the link can appear below the original article.

This blog already advertised a [**Webmention.io**](https://webmention.io/) endpoint. The missing piece was displaying the mentions it had collected. A small JavaScript file now requests the public mentions for each post's canonical URL and builds the section automatically when the page opens.

Mentions and replies appear as a numbered list of links and authors. Likes and reposts have their own counts and rows of overlapping avatars. The content stays on its original site. Each link takes you to the conversation. The existing GitHub comments are still available, too.

## A small addition to a static blog

The implementation uses a Jekyll include, a stylesheet and plain JavaScript. There is no extra Jekyll plugin or change to the deployment workflow. **Webmention.io** handles receiving and verifying links, while the browser loads the results through its public API.

I tried it with the [geobounds post](https://dieghernan.github.io/202602_geobounds/), which already had mentions, and with a recent post that had none. Both cases matter: an empty section should still explain how to join in.

Sharing a link on a social network only brings reactions here if a bridge sends them as Webmentions.

## Send a link

Written something that links to this post? Open **Shared your thoughts on this post? Drop your link here!** below and submit your page's URL. The form works without JavaScript, although displaying existing mentions requires it.

Thanks to **Matt Hobbs** for the inspiration and for sharing his [implementation](https://gist.github.com/Nooshu/121e5bf7f3d5c6528413c57db257894f). It is a nice way to let a static blog take part in a wider conversation.

<div role="note" aria-label="Note" class="callout-note" markdown="1">
<p><strong>AI assistance:</strong> I wrote this post with help from
<strong>Codex</strong>, including drafting and editing the text. Codex also
helped implement and test the Webmentions section. The header image was
also generated with AI.</p>
</div>
