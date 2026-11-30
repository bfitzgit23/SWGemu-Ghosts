#!/usr/bin/env python3
"""Post patch notes to the Ghosts Discord channel.

    python3 tools/post_discord.py notes.md
    echo "hello" | python3 tools/post_discord.py

Reads the webhook URL from ~/.config/ghosts/discord-webhook so the secret never
lives in the repository. Long text is split into <=1900 character messages at
line boundaries (Discord's hard cap is 2000).
"""

import json
import os
import sys
import urllib.error
import urllib.request

WEBHOOK_FILE = os.path.expanduser("~/.config/ghosts/discord-webhook")
LIMIT = 1900


def chunks(text, limit=LIMIT):
    part = []
    size = 0
    for line in text.splitlines(keepends=True):
        while len(line) > limit:
            if part:
                yield "".join(part)
                part, size = [], 0
            yield line[:limit]
            line = line[limit:]
        if size + len(line) > limit:
            yield "".join(part)
            part, size = [], 0
        part.append(line)
        size += len(line)
    if part:
        yield "".join(part)


def post(url, content):
    body = json.dumps({"content": content}).encode()
    req = urllib.request.Request(
        url, data=body,
        headers={"Content-Type": "application/json",
                 "User-Agent": "GhostsPatchNotes/1.0"})
    with urllib.request.urlopen(req, timeout=20) as resp:
        return resp.status


def main():
    if len(sys.argv) > 1:
        with open(sys.argv[1], encoding="utf-8") as fh:
            text = fh.read()
    else:
        text = sys.stdin.read()
    text = text.strip()
    if not text:
        print("nothing to post", file=sys.stderr)
        return 1
    with open(WEBHOOK_FILE, encoding="utf-8") as fh:
        url = fh.read().strip()
    if not url.startswith("https://discord.com/api/webhooks/"):
        print("webhook file does not contain a Discord webhook URL", file=sys.stderr)
        return 1
    status = 0
    for i, part in enumerate(chunks(text), 1):
        try:
            code = post(url, part)
            print("message %d: HTTP %d" % (i, code))
            status = code
        except urllib.error.HTTPError as exc:
            print("message %d: HTTP %d %s" % (i, exc.code, exc.reason), file=sys.stderr)
            print(exc.read().decode("utf-8", "replace")[:500], file=sys.stderr)
            return exc.code
    return 0 if status in (200, 204) else 1


if __name__ == "__main__":
    sys.exit(main())
