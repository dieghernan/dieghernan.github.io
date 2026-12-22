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
  // Avatars shown in each group until the reader asks for the rest.
  const visibleAvatars = 8;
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
    if (labels[type]) {
      if (!reactions.has(type)) {
        const group = document.createElement('div');
        group.className = 'small';
        const summary = document.createElement('h3');
        summary.className = 'h6';
        const list = document.createElement('div');
        list.className = 'avatar-stack avatar-stack-lg';
        const more = document.createElement('button');
        more.type = 'button';
        more.className = 'btn btn-outline theme-primary btn-sm d-block mt-3';
        more.hidden = true;
        more.addEventListener('click', () => showAll(type));
        group.append(summary, list, more);
        reactionResults.append(group);
        reactionResults.hidden = false;
        reactions.set(type, { summary, list, more, waiting: [], expanded: false, count: 0 });
      }
      const group = reactions.get(type);
      const name = mention.author?.name || new URL(url).hostname;
      group.summary.textContent = `${labels[type]} (${++group.count})`;
      const reaction = { name, url, photo: mention.author?.photo };
      if (group.expanded || group.count <= visibleAvatars) {
        group.list.append(makeReaction(reaction));
      } else {
        group.waiting.push(reaction);
        group.more.textContent = `Show ${group.waiting.length} more`;
        group.more.setAttribute('aria-label', `Show ${group.waiting.length} more ${labels[type].toLowerCase()}`);
        group.more.hidden = false;
      }
      return;
    }
    const article = document.createElement('li');
    article.className = 'mb-3';
    const authorName = mention.author?.name || new URL(url).hostname;
    article.append(link(url, url));
    if (mention.author?.name) {
      article.append(document.createTextNode(' by '));
      article.append(link(authorName, safeURL(mention.author?.url) || url));
    }
    results.append(article);
    results.hidden = false;
  }

  function makeReaction({ name, url, photo }) {
    const reaction = makeAvatar(link('', url), name, photo);
    reaction.title = name;
    reaction.setAttribute('aria-label', name);
    return reaction;
  }

  // The photos of the waiting avatars download only now.
  function showAll(type) {
    const group = reactions.get(type);
    const added = group.waiting.splice(0).map(makeReaction);
    group.expanded = true;
    group.list.append(...added);
    added[0]?.focus();
    group.more.hidden = true;
  }

  // A Bootstrap avatar: the author's photo, or their initial when there is none or it fails.
  function makeAvatar(avatar, authorName, photoURL) {
    avatar.className = 'avatar text-decoration-none';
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
    button.disabled = true;
    status.textContent = 'Loading mentions…';
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 15000);
    try {
      const endpoint = new URL('https://webmention.io/api/mentions.jf2');
      endpoint.search = new URLSearchParams({
        target: section.dataset.target, 'per-page': '100', page: String(page),
        'sort-dir': 'up'
      });
      const response = await fetch(endpoint, { signal: controller.signal, credentials: 'omit', referrerPolicy: 'no-referrer' });
      if (!response.ok) throw new Error('Could not load mentions');
      const feed = await response.json();
      if (!Array.isArray(feed.children)) throw new Error('Invalid feed');
      feed.children.forEach(render);
      page += 1;
      const more = feed.paging?.['total-pages']
        ? page < feed.paging['total-pages'] : feed.children.length === 100;
      button.hidden = !more;
      button.textContent = 'Load more mentions';
      status.textContent = seen.size ? `${seen.size} ${seen.size === 1 ? 'mention' : 'mentions'}` : 'No mentions yet. Linked to this post? Share your page below.';
      for (const name of ['border-start', 'border-3', 'bg-1', 'px-5', 'py-4']) status.classList.toggle(name, seen.size === 0);
    } catch {
      status.textContent = 'Mentions could not be loaded. Please try again.';
      button.hidden = false;
      button.textContent = 'Try again';
    } finally {
      clearTimeout(timeout);
      button.disabled = false;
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
