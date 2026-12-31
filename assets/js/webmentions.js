/* Public webmention.io data is rendered as plain text, never as HTML. */
(() => {
  const section = document.querySelector('[data-webmentions]');
  if (!section) return;
  const button = section.querySelector('[data-webmentions-load]');
  const status = section.querySelector('[data-webmentions-status]');
  const results = section.querySelector('[data-webmentions-results]');
  const reactionResults = section.querySelector('[data-webmentions-reactions]');
  const reactions = new Map();
  const seen = new Set();
  // Avatars shown in each group. A last circle counts the rest.
  const visibleAvatars = 8;
  // Four digits do not fit in the circle: 1,992 shows as 1K.
  const shortCount = new Intl.NumberFormat('en', { notation: 'compact', maximumFractionDigits: 0, roundingMode: 'floor' });
  let page = 0;

  function safeURL(value) {
    try {
      const url = new URL(value);
      return ['https:', 'http:'].includes(url.protocol) ? url.href : null;
    } catch {
      return null;
    }
  }

  function render(mention) {
    if (mention['wm-private'] || mention['wm-deleted']) return;
    const url = safeURL(mention.url) || safeURL(mention['wm-source']);
    if (!url) return;
    const key = mention['wm-id'] || url;
    if (seen.has(key)) return;
    seen.add(key);
    const type = mention['wm-property'];
    const labels = { 'like-of': 'Likes', 'repost-of': 'Reposts', 'bookmark-of': 'Bookmarks' };
    const icons = { 'like-of': 'heart', 'repost-of': 'repeat', 'bookmark-of': 'bookmark' };
    if (labels[type]) {
      if (!reactions.has(type)) {
        const group = document.createElement('div');
        group.className = 'small';
        const summary = document.createElement('h3');
        summary.className = 'h6 d-flex align-items-center gap-2 mb-3';
        const icon = document.createElement('i');
        icon.className = `bi bi-${icons[type]} fg-info`;
        icon.setAttribute('aria-hidden', 'true');
        const total = document.createElement('span');
        total.className = 'fg-secondary fw-normal';
        summary.append(icon, `${labels[type]} `, total);
        const list = document.createElement('div');
        list.className = 'avatar-stack avatar-stack-lg';
        group.append(summary, list);
        reactionResults.append(group);
        reactionResults.hidden = false;
        reactions.set(type, { total, list, more: null, count: 0 });
      }
      const group = reactions.get(type);
      const name = mention.author?.name || new URL(url).hostname;
      group.total.textContent = ++group.count;
      if (group.count <= visibleAvatars) {
        const reactionLink = makeAvatar(link('', url), name, mention.author?.photo);
        reactionLink.title = name;
        reactionLink.setAttribute('aria-label', name);
        group.list.append(reactionLink);
        return;
      }
      if (!group.more) {
        group.more = document.createElement('span');
        group.more.className = 'avatar border-secondary bg-subtle-info fs-sm fw-bold';
        group.more.setAttribute('role', 'img');
        group.list.append(group.more);
      }
      const rest = group.count - visibleAvatars;
      group.more.textContent = `+${shortCount.format(rest)}`;
      group.more.setAttribute('aria-label', `${rest} more`);
      return;
    }
    const article = document.createElement('li');
    article.className = 'd-flex align-items-baseline gap-3 mb-2';
    const icon = document.createElement('i');
    icon.className = `bi bi-${type === 'in-reply-to' ? 'reply' : 'link-45deg'} fg-info`;
    icon.setAttribute('aria-hidden', 'true');
    const text = document.createElement('div');
    text.className = 'text-truncate';
    const { title, detail } = describe(mention, url);
    const mentionLink = link(title, url);
    mentionLink.className = 'fw-semibold';
    text.append(mentionLink);
    if (detail) {
      const source = document.createElement('span');
      source.className = 'fg-secondary small';
      source.textContent = ` · ${detail}`;
      text.append(source);
    }
    const body = document.createElement('div');
    // Let long titles and replies shorten inside the row.
    body.style.minWidth = '0';
    body.append(text);
    const reply = type === 'in-reply-to' ? replyText(mention.content?.text) : '';
    if (reply) {
      const quote = document.createElement('p');
      quote.className = 'mb-0 text-truncate';
      quote.textContent = reply;
      body.append(quote);
    }
    article.append(icon, body);
    results.append(article);
    results.hidden = false;
  }

  // A reply in one line, without the names it is addressed to.
  function replyText(value) {
    if (typeof value !== 'string') return '';
    return value.replace(/\s+/g, ' ').trim().replace(/^(?:@[\w.-]+(?:@[\w.-]+)?\s+)+/, '');
  }

  // Many sites send no author. Use the page's title then, or its host and path.
  function describe(mention, url) {
    const { hostname, pathname, search } = new URL(url);
    const host = hostname.replace(/^www\./, '');
    // Mastodon names can carry custom emoji as :shortcodes:.
    const author = (mention.author?.name || '').replace(/:\w+:/g, '').trim();
    const name = author || (typeof mention.name === 'string' ? mention.name.trim() : '');
    if (name) return { title: name, detail: host };
    let path = pathname.replace(/\/$/, '') + search;
    try {
      path = decodeURIComponent(path);
    } catch {
      // Keep the encoded path.
    }
    return { title: host, detail: path };
  }

  // A Bootstrap avatar: the author's photo, or their initial when there is none or it fails.
  function makeAvatar(avatar, authorName, photoURL) {
    avatar.className = 'avatar border-secondary';
    // Take a whole character, so a name that starts with an emoji keeps it.
    const initial = () => { avatar.textContent = Array.from(authorName.trim())[0] || '?'; };
    const photo = safeURL(photoURL);
    if (photo && photo.startsWith('https:')) {
      const image = document.createElement('img');
      image.className = 'avatar-img';
      image.src = photo;
      image.alt = '';
      image.loading = 'lazy';
      image.referrerPolicy = 'no-referrer';
      image.addEventListener('error', initial);
      avatar.append(image);
    } else {
      initial();
    }
    return avatar;
  }

  function link(text, url) {
    const anchor = document.createElement('a');
    anchor.href = url;
    anchor.rel = 'nofollow ugc noopener';
    anchor.textContent = text;
    return anchor;
  }

  async function loadMentions() {
    if (button.hasAttribute('aria-disabled')) return;
    button.setAttribute('aria-disabled', 'true');
    status.textContent = 'Loading mentions…';
    let timeout;
    try {
      let signal;
      if (typeof AbortSignal !== 'undefined' && typeof AbortSignal.timeout === 'function') {
        signal = AbortSignal.timeout(15000);
      } else {
        const controller = new AbortController();
        signal = controller.signal;
        timeout = setTimeout(() => controller.abort(), 15000);
      }
      const endpoint = new URL('https://webmention.io/api/mentions.jf2');
      endpoint.search = new URLSearchParams({
        target: section.dataset.target, 'per-page': '100', page: String(page),
        'sort-dir': 'up'
      });
      const response = await fetch(endpoint, { signal, credentials: 'omit', referrerPolicy: 'no-referrer' });
      if (!response.ok) throw new Error('Could not load mentions');
      const feed = await response.json();
      if (!Array.isArray(feed.children)) throw new Error('Invalid feed');
      feed.children.forEach(render);
      page += 1;
      const more = feed.paging?.['total-pages']
        ? page < feed.paging['total-pages'] : feed.children.length === 100;
      const moveFocus = !more && document.activeElement === button;
      button.hidden = !more;
      button.textContent = 'Load more mentions';
      status.textContent = seen.size ? `${seen.size} ${seen.size === 1 ? 'mention' : 'mentions'}` : 'No mentions yet. Linked to this post? Share your page below.';
      if (moveFocus) status.focus();
      for (const name of ['border-start', 'border-3', 'bg-1', 'px-5', 'py-4']) status.classList.toggle(name, seen.size === 0);
    } catch {
      status.textContent = 'Mentions could not be loaded. Please try again.';
      button.hidden = false;
      button.textContent = 'Try again';
    } finally {
      clearTimeout(timeout);
      button.removeAttribute('aria-disabled');
    }
  }

  button.addEventListener('click', loadMentions);
  // Wait until the reader gets close, so mentions do not compete with the article.
  const observer = new IntersectionObserver((entries) => {
    if (!entries.some((entry) => entry.isIntersecting)) return;
    observer.disconnect();
    loadMentions();
  }, { rootMargin: '1000px 0px' });
  observer.observe(section);
})();
