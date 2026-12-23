#!/usr/bin/env python3
"""Send post Webmentions after deployment, using a durable per-target ledger."""
import argparse
from datetime import date, timedelta
import hashlib
from functools import partial
from http.client import HTTPConnection, HTTPSConnection
from html.parser import HTMLParser
import ipaddress
import json
from pathlib import Path
import re
import socket
from urllib.parse import urlencode, urldefrag, urljoin, urlsplit
from urllib.request import (build_opener, getproxies, HTTPHandler, HTTPSHandler,
                            HTTPRedirectHandler, ProxyHandler, Request)

ORIGIN = 'https://dieghernan.github.io'
LIMIT = 4 * 1024 * 1024
LEDGER_VERSION = 3
# Give up on a target after this many failures over at least this many days, so
# neither a short outage nor several deployments in one day discard it.
MAX_ATTEMPTS = 5
MIN_RETRY_DAYS = 7


def internal(url):
    p = urlsplit(url)
    path = p.path
    chulapa = path == '/chulapa' or path.startswith('/chulapa/')
    return ((p.hostname or '').lower().rstrip('.') == urlsplit(ORIGIN).hostname
            and not chulapa)
VOID = set('area base br col embed hr img input link meta param source track wbr'.split())


def allowed(url, external=True):
    try:
        p = urlsplit(url)
        host = (p.hostname or '').lower().rstrip('.')
        return (p.scheme in ('http', 'https') and bool(host)
                and not p.username and not p.password and p.port in (None, 80, 443)
                and (host == 'fed.brid.gy' or not host.endswith('.fed.brid.gy'))
                and (not external or not internal(url)))
    except ValueError:
        return False


def bridgy_target(url):
    """Only the Bridgy Fed root is a valid publishing target."""
    try:
        p = urlsplit(url)
        return (p.scheme == 'https'
                and (p.hostname or '').lower().rstrip('.') == 'fed.brid.gy'
                and not p.username and not p.password and p.port in (None, 443)
                and p.path in ('', '/') and not p.query and not p.fragment)
    except ValueError:
        return False


def allowed_target(url):
    """Filter links that may become outgoing Webmention targets."""
    try:
        host = (urlsplit(url).hostname or '').lower().rstrip('.')
        return allowed(url) and (host != 'fed.brid.gy' or bridgy_target(url))
    except ValueError:
        return False


def validate_request(url):
    if not allowed(url, external=False):
        raise ValueError('Excluded URL')
    p = urlsplit(url)
    addresses = socket.getaddrinfo(p.hostname, p.port or (443 if p.scheme == 'https' else 80), type=socket.SOCK_STREAM)
    if not addresses or any(not ipaddress.ip_address(a[4][0]).is_global for a in addresses):
        raise ValueError('Non-public destination')
    return addresses


def connect_addresses(addresses, address, timeout=15, source_address=None):
    """Connect to a validated sockaddr, without resolving the hostname again."""
    last_error = None
    for family, kind, protocol, _, sockaddr in addresses:
        sock = socket.socket(family, kind, protocol)
        try:
            sock.settimeout(timeout)
            if source_address:
                sock.bind(source_address)
            sock.connect(sockaddr)
            return sock
        except OSError as error:
            sock.close()
            last_error = error
    raise last_error or OSError('No validated addresses')


class PinnedConnection:
    def __init__(self, *args, addresses, **kwargs):
        super().__init__(*args, **kwargs)
        self._create_connection = partial(connect_addresses, addresses)


class PinnedHTTPConnection(PinnedConnection, HTTPConnection):
    pass


class PinnedHTTPSConnection(PinnedConnection, HTTPSConnection):
    # HTTPSConnection keeps the original hostname for TLS SNI/certificate checks.
    pass


class PublicHTTPHandler(HTTPHandler):
    def http_open(self, req):
        connection = partial(PinnedHTTPConnection, addresses=validate_request(req.full_url))
        return self.do_open(connection, req)


class PublicHTTPSHandler(HTTPSHandler):
    def https_open(self, req):
        connection = partial(PinnedHTTPSConnection, addresses=validate_request(req.full_url))
        return self.do_open(connection, req, context=self._context)


class SafeRedirects(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        # Never replay a form submission to a redirected endpoint.
        if req.get_method() != 'GET':
            raise ValueError('Endpoint redirected the submission')
        external = not internal(req.full_url)
        if not allowed(newurl, external=external):
            raise ValueError('Excluded redirect destination')
        return super().redirect_request(req, fp, code, msg, headers, newurl)


def fetch(url, data=None):
    # A forward proxy resolves destinations itself, so address pinning cannot be
    # guaranteed. Fail closed rather than bypass a configured environment proxy.
    if any(getproxies().get(key) for key in ('http', 'https', 'all')):
        raise ValueError('DNS pinning requires direct egress; configured proxies are unsupported')
    headers = {'User-Agent': 'dieghernan-Webmentions/1.0 (+https://dieghernan.github.io/)'}
    if data is not None:
        headers['Content-Type'] = 'application/x-www-form-urlencoded'
    with build_opener(ProxyHandler({}), PublicHTTPHandler(), PublicHTTPSHandler(), SafeRedirects()).open(Request(url, data=data, headers=headers), timeout=15) as r:
        body = r.read(LIMIT + 1)
        if len(body) > LIMIT:
            raise ValueError('Response too large')
        return r.geturl(), r.headers, body.decode(r.headers.get_content_charset() or 'utf-8', errors='replace')


class Page(HTMLParser):
    def __init__(self, html):
        super().__init__(convert_charrefs=True)
        self.canonical = None
        self.post = False
        self.project = False
        self.targets = set()
        self.bridgy_targets = set()
        self.endpoints = []
        self.stack = []
        self.content = []
        self.depth = None
        self.skipping = False
        self.schema = None
        self.feed(html)

    def handle_comment(self, data):
        # The theme marks navigation inside the article, such as the series
        # panel. It is not the post's content: a new chapter must not resend
        # the webmentions of the others.
        if data.strip() == 'chulapa-search-skip':
            self.skipping = True
        elif data.strip() == '/chulapa-search-skip':
            self.skipping = False

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        classes = (a.get('class') or '').split()
        if tag == 'link' and 'canonical' in (a.get('rel') or '').lower().split():
            self.canonical = a.get('href')
        if tag in ('link', 'a') and 'webmention' in (a.get('rel') or '').lower().split() and a.get('href'):
            self.endpoints.append(a['href'])
        if tag == 'a' and 'u-bridgy-fed' in classes and bridgy_target(a.get('href', '')):
            self.bridgy_targets.add(a['href'])
        if tag == 'script' and a.get('type') == 'application/ld+json':
            self.schema = []
        if self.depth is None and 'e-content' in classes:
            self.depth = len(self.stack)
        if self.depth is not None and not self.skipping:
            self.content.append(self.get_starttag_text())
            if tag == 'a' and a.get('href'):
                self.targets.add(a['href'])
        if tag not in VOID:
            self.stack.append(tag)

    def handle_startendtag(self, tag, attrs):
        self.handle_starttag(tag, attrs)
        if tag not in VOID:
            self.handle_endtag(tag)

    def handle_endtag(self, tag):
        if self.depth is not None and not self.skipping:
            self.content.append('</' + tag + '>')
        if tag in self.stack:
            pos = len(self.stack) - 1 - self.stack[::-1].index(tag)
            del self.stack[pos:]
        if self.depth is not None and len(self.stack) <= self.depth:
            self.depth = None
        if tag == 'script' and self.schema is not None:
            try:
                data = json.loads(''.join(self.schema))
                self.post |= has_post(data)
                self.project |= has_project(data)
            except ValueError:
                pass
            self.schema = None

    def handle_data(self, data):
        if self.depth is not None and not self.skipping:
            self.content.append(data)
        if self.schema is not None:
            self.schema.append(data)

    @property
    def digest(self):
        return hashlib.sha256(''.join(self.content).encode()).hexdigest()


def has_post(data):
    if isinstance(data, list):
        return any(has_post(x) for x in data)
    if isinstance(data, dict):
        types = data.get('@type', [])
        if types == 'BlogPosting' or isinstance(types, list) and 'BlogPosting' in types:
            return True
        return has_post(data.get('@graph', []))
    return False


def has_project(data):
    if isinstance(data, list):
        return any(has_project(x) for x in data)
    if isinstance(data, dict):
        types = data.get('@type', [])
        if types == 'WebPage' or isinstance(types, list) and 'WebPage' in types:
            return True
        return has_project(data.get('@graph', []))
    return False


def posts_in(site):
    posts = {}
    for path in sorted(Path(site).rglob('*.html')):
        page = Page(path.read_text(encoding='utf-8'))
        is_project = (page.project and page.canonical
                      and page.canonical.startswith(ORIGIN + '/projects/'))
        if not (page.post or is_project) or not page.canonical or not page.content:
            continue
        if not page.canonical.startswith(ORIGIN + '/'):
            raise ValueError('Unexpected canonical URL')
        raw_targets = page.targets | page.bridgy_targets
        targets = sorted({urldefrag(urljoin(page.canonical, t))[0] for t in raw_targets
                          if allowed_target(urljoin(page.canonical, t))})
        posts[page.canonical] = {'digest': page.digest, 'targets': targets}
    if not posts:
        raise ValueError('No published posts found; refusing to initialize an empty ledger')
    return posts


def header_parts(value, separator):
    """Split Link values/parameters outside quoted strings and URI brackets."""
    start = 0
    quoted = escaped = bracketed = False
    for index, char in enumerate(value):
        if escaped:
            escaped = False
        elif quoted and char == '\\':
            escaped = True
        elif char == '"' and not bracketed:
            quoted = not quoted
        elif not quoted:
            if char == '<':
                bracketed = True
            elif char == '>':
                bracketed = False
            elif char == separator and not bracketed:
                yield value[start:index].strip()
                start = index + 1
    yield value[start:].strip()


def header_endpoints(header):
    for link in header_parts(header, ','):
        match = re.fullmatch(r'<([^>]+)>(.*)', link)
        if not match:
            continue
        for parameter in header_parts(match[2], ';'):
            name, equals, value = parameter.partition('=')
            if equals and name.strip().lower() == 'rel':
                value = value.strip()
                if value.startswith('"'):
                    quoted = re.fullmatch(r'"((?:[^"\\]|\\.)*)"', value)
                    if not quoted:
                        break
                    value = re.sub(r'\\(.)', r'\1', quoted[1])
                if 'webmention' in value.lower().split():
                    yield match[1]
                break


def discover(target, request=fetch):
    final, headers, html = request(target)
    # RFC 8288 Link headers take precedence over HTML discovery.
    for header in headers.get_all('Link', []):
        for value in header_endpoints(header):
            endpoint = urljoin(final, value)
            if allowed(endpoint):
                return endpoint
    for value in Page(html).endpoints:
        endpoint = urljoin(final, value)
        if allowed(endpoint):
            return endpoint
    return None


def failed_target(previous, digest, target, error, today):
    """Count the failures of a target since the article last changed."""
    if previous.get('digest') != digest:
        previous = {}
    attempts = previous.get('attempts', 0) + 1
    since = previous.get('since', today.isoformat())
    expired = (attempts >= MAX_ATTEMPTS
               and today - date.fromisoformat(since) >= timedelta(days=MIN_RETRY_DAYS))
    # Bridgy Fed publishes the article, so it is always retried.
    return {
        'status': 'gave_up' if expired and not bridgy_target(target) else 'retry_target',
        'error': type(error).__name__,
        'attempts': attempts,
        'since': since,
        'digest': digest,
    }


def process(posts, state, request=fetch, checkpoint=lambda: None, today=None):
    today = today or date.today()
    if state is None:
        state = {'version': LEDGER_VERSION, 'posts': {}, 'results': {}}
    if state.get('version') not in (1, 2, LEDGER_VERSION) or not isinstance(state.get('posts'), dict):
        raise ValueError('Unknown ledger format')
    if state['version'] != LEDGER_VERSION:
        # The old baseline included historical links that were never sent.
        # Reset once, before delivery, so interrupted runs resume the new ledger.
        state.clear()
        state.update({'version': LEDGER_VERSION, 'posts': {}, 'results': {}})
        checkpoint()
        print('Rebuilding delivery ledger: historical posts will be processed once.')
    results = state.setdefault('results', {})
    if not isinstance(results, dict):
        raise ValueError('Unknown result ledger format')

    def record_result(source, target, result):
        post_results = results.setdefault(source, {})
        if not isinstance(post_results, dict):
            raise ValueError('Unknown result ledger format')
        post_results[target] = result
        checkpoint()

    for source, post in posts.items():
        seen = state['posts'].setdefault(source, {})
        pending = [t for t in post['targets'] if seen.get(t) != post['digest']]
        if not pending:
            continue
        try:
            final, _, html = request(source)
            live = Page(html)
            if final != source or live.canonical != source or live.digest != post['digest']:
                raise ValueError('Published article does not match the deployed artifact yet')
        except Exception as error:
            for target in pending:
                previous = results.get(source, {}).get(target, {})
                record_result(source, target, {
                    **{key: previous[key] for key in ('attempts', 'since', 'digest') if key in previous},
                    'status': 'retry_source',
                    'error': type(error).__name__,
                })
            print(f'Retry source {source}: {type(error).__name__}: {error}')
            continue
        for target in pending:
            try:
                endpoint = discover(target, request)
                if endpoint:
                    request(endpoint, urlencode({'source': source, 'target': target}).encode())
                    result = 'accepted'
                    print(f'Accepted: {source} -> {target}')
                else:
                    result = 'no_endpoint'
                    print(f'No endpoint: {target}')
                seen[target] = post['digest']
                record_result(source, target, {'status': result})
            except Exception as error:
                previous = results.get(source, {}).get(target, {})
                result = failed_target(previous, post['digest'], target, error, today)
                if result['status'] == 'gave_up':
                    seen[target] = post['digest']
                record_result(source, target, result)
                action = 'Gave up on' if result['status'] == 'gave_up' else 'Retry target'
                print(f'{action} {target}: {type(error).__name__}: {error}')
    return state


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--site', required=True)
    parser.add_argument('--state', required=True)
    parser.add_argument('--dry-run', action='store_true')
    args = parser.parse_args()
    posts = posts_in(args.site)
    path = Path(args.state)
    state = (json.loads(path.read_text(encoding='utf-8')) if path.exists()
             else {'version': LEDGER_VERSION, 'posts': {}, 'results': {}})
    if args.dry_run:
        print(f'Dry run: {len(posts)} posts, {sum(len(p["targets"]) for p in posts.values())} eligible links; no requests or writes.')
        return
    def save():
        temporary = path.with_suffix(path.suffix + '.tmp')
        temporary.write_text(json.dumps(state, indent=2, sort_keys=True) + '\n', encoding='utf-8')
        temporary.replace(path)
    state = process(posts, state, checkpoint=save)
    save()


if __name__ == '__main__':
    main()
