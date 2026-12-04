#!/usr/bin/env python3
"""Publish patch note entries to swg-ghosts.online without losing published entries.

    python3 tools/publish_patch_notes.py entry.html            # publish
    python3 tools/publish_patch_notes.py entry.html --dry-run  # merge only, no upload
    python3 tools/publish_patch_notes.py entry.html --force    # allow a duplicate heading

`entry.html` is a fragment: one or more complete `<div class="pn-entry"> ... </div>`
blocks, nothing else. It is inserted at the top of the page, above the current
newest entry.

The script never reads the repo copy of patch-notes.html - that copy drifted once
and would have deleted twelve published entries. Every run pulls the live page,
merges the fragment into it, uploads, verifies over HTTPS, and restores the
timestamped backup if verification fails.

The page is served through Cloudflare, which appends an analytics <script> that
is not part of the file on disk. That injection is stripped from every fetch so
it can never be written back into the page.

Exit codes: 0 published (or dry run clean), 1 fragment rejected, 2 upload or
verification failed and the previous page was restored.
"""

import argparse
import datetime
import hashlib
import html
import io
import os
import re
import shutil
import sys
import urllib.request

URL = "https://swg-ghosts.online/patch-notes.html"
TARGET = "/var/www/html/patch-notes.html"
ENTRY_TAG = '<div class="pn-entry">'
HEADING_RE = re.compile(r"<h2>(.*?)</h2>", re.S)
TAG_RE = re.compile(r"</?(div|ul|li|h2|h3|span|strong|em|p)\b[^>]*>", re.I)
CF_BEACON_RE = re.compile(
    r"<script[^>]*static\.cloudflareinsights\.com[^>]*>\s*</script>\s*", re.S)


def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": "GhostsPatchNotes/1.0"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        return resp.status, resp.read().decode("utf-8")


def clean(page):
    """Drop response-only injections so they are never written back to disk."""
    return CF_BEACON_RE.sub("", page)


def size(text):
    return len(text.encode("utf-8"))


def check_balance(page):
    """Return a list of tag-balance problems (empty means balanced)."""
    stack, problems = [], []
    for match in TAG_RE.finditer(page):
        token, name = match.group(0), match.group(1).lower()
        if token.startswith("</"):
            if stack and stack[-1] == name:
                stack.pop()
            else:
                problems.append("unexpected </%s>" % name)
        else:
            stack.append(name)
    problems.extend("unclosed <%s>" % tag for tag in stack)
    return problems


def headings(page):
    out = []
    for raw in HEADING_RE.findall(page):
        text = html.unescape(re.sub(r"<[^>]+>", " ", raw))
        out.append(" ".join(text.split()))
    return out


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("fragment")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--url", default=URL,
                        help="page to pull and verify (default: production)")
    parser.add_argument("--target", default=TARGET,
                        help="file to install (default: production document root)")
    args = parser.parse_args()

    try:
        fragment = io.open(args.fragment, encoding="utf-8").read().strip()
    except OSError as exc:
        print("cannot read fragment: %s" % exc, file=sys.stderr)
        return 1

    if not fragment:
        print("fragment is empty", file=sys.stderr)
        return 1
    if re.search(r"<(html|head|body)\b", fragment, re.I):
        print("fragment looks like a whole page; pass only pn-entry blocks", file=sys.stderr)
        return 1
    if ENTRY_TAG not in fragment:
        print("fragment has no %s block" % ENTRY_TAG, file=sys.stderr)
        return 1
    if "cloudflareinsights" in fragment:
        print("fragment contains a Cloudflare beacon; strip it first", file=sys.stderr)
        return 1
    problems = check_balance(fragment)
    if problems:
        print("fragment is not balanced: %s" % ", ".join(problems[:5]), file=sys.stderr)
        return 1

    status, served_now = fetch(args.url)
    live = clean(served_now)
    if status != 200:
        print("live page returned HTTP %s" % status, file=sys.stderr)
        return 1
    if ENTRY_TAG not in live or size(live) < 20000:
        print("live page does not look like the patch notes (%d bytes); refusing"
              % size(live), file=sys.stderr)
        return 1

    live_headings = headings(live)
    new_headings = headings(fragment)
    clashes = [h for h in new_headings if h in live_headings]
    if clashes and not args.force:
        print("already published: %s" % ", ".join(clashes), file=sys.stderr)
        print("nothing uploaded", file=sys.stderr)
        return 1

    first_entry = live.index(ENTRY_TAG)
    anchor = first_entry
    comment_start = live.rfind("<!--", 0, first_entry)
    if comment_start != -1:
        comment_end = live.find("-->", comment_start)
        if comment_end != -1 and not live[comment_end + 3:first_entry].strip():
            anchor = comment_start
    merged = live[:anchor] + fragment + "\n\n" + live[anchor:]

    live_entries = live.count(ENTRY_TAG)
    merged_entries = merged.count(ENTRY_TAG)
    if merged_entries != live_entries + fragment.count(ENTRY_TAG):
        print("entry count did not add up (%d -> %d)" % (live_entries, merged_entries),
              file=sys.stderr)
        return 1
    problems = check_balance(merged)
    if problems:
        print("merged page is not balanced: %s" % ", ".join(problems[:5]), file=sys.stderr)
        return 1
    if "cloudflareinsights" in merged:
        print("refusing to write a page containing the Cloudflare beacon", file=sys.stderr)
        return 1

    print("live: %d entries, %d bytes" % (live_entries, size(live)))
    print("new:  %s" % " | ".join(new_headings))
    print("top three after publish: %s" % " | ".join(headings(merged)[:3]))

    if args.dry_run:
        print("dry run: nothing uploaded")
        return 0

    stamp = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    backup = "%s.bak-publish-%s" % (args.target, stamp)
    temp = args.target + ".new"
    io.open(temp, "w", encoding="utf-8", newline="").write(merged)

    shutil.copy2(args.target, backup)
    os.chmod(temp, os.stat(args.target).st_mode & 0o777)
    os.replace(temp, args.target)
    print("backup: %s" % backup)

    status, served = fetch(args.url + "?v=" + stamp)
    served = clean(served)
    served_headings = headings(served)
    ok = (status == 200
          and served.count(ENTRY_TAG) == merged_entries
          and all(h in served_headings for h in new_headings)
          and live_headings[0] in served_headings)
    if not ok:
        print("verification failed (http %s, %d bytes, %d entries); restoring"
              % (status, size(served), served.count(ENTRY_TAG)), file=sys.stderr)
        shutil.copy2(backup, args.target)
        status, restored = fetch(args.url + "?restore=" + stamp)
        restored = clean(restored)
        print("restored: http %s, %d bytes, %d entries"
              % (status, size(restored), restored.count(ENTRY_TAG)), file=sys.stderr)
        return 2

    with io.open(args.target, encoding="utf-8") as fh:
        on_disk = fh.read()
    if "cloudflareinsights" in on_disk:
        print("warning: beacon found in %s" % args.target, file=sys.stderr)

    print("published and verified over HTTPS: %d entries, %d bytes (sha256 %s)"
          % (merged_entries, size(served),
             hashlib.sha256(served.encode("utf-8")).hexdigest()[:12]))
    print("refresh the local copy with: scp precu:%s ./patch-notes.html" % args.target)
    return 0


if __name__ == "__main__":
    sys.exit(main())
