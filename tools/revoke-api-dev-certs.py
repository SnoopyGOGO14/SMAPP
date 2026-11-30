#!/usr/bin/env python3
"""revoke-api-dev-certs.py — clears the way for a cloud-signed build.

Each device build runs on a fresh cloud Mac. Automatic signing makes a
development certificate named "Created via API" whose private key
stays on that Mac and is thrown away with it, so the next build is
refused ("already has an Apple Development signing certificate for
this machine, but its private key is not installed"). This revokes
those certificates first — only development ones, only those the API
key itself created. Anything else is left alone.

Reads ASC_KEY_ID, ASC_ISSUER_ID and the key file path (argument 1).
Never prints the key. A failure here is reported and not fatal: the
build then says plainly if a certificate is in its way.
"""
import json
import os
import sys
import time
import urllib.request

import jwt  # PyJWT, with the cryptography package for ES256

API = "https://api.appstoreconnect.apple.com/v1/certificates"


def token(key_path):
    with open(key_path) as handle:
        key = handle.read()
    now = int(time.time())
    return jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"], "iat": now, "exp": now + 600, "aud": "appstoreconnect-v1"},
        key,
        algorithm="ES256",
        headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"},
    )


def call(method, url, bearer):
    request = urllib.request.Request(url, method=method, headers={"Authorization": f"Bearer {bearer}"})
    with urllib.request.urlopen(request, timeout=30) as response:
        body = response.read()
    return json.loads(body) if body else {}


def main():
    bearer = token(sys.argv[1])
    listing = call("GET", API + "?limit=200", bearer)
    revoked = 0
    for item in listing.get("data", []):
        attributes = item.get("attributes", {})
        kind = attributes.get("certificateType", "")
        name = (attributes.get("displayName") or attributes.get("name") or "")
        if kind in ("DEVELOPMENT", "IOS_DEVELOPMENT") and "Created via API" in name:
            call("DELETE", f"{API}/{item['id']}", bearer)
            revoked += 1
    print(f"development certificates created by the API key and revoked: {revoked}")


if __name__ == "__main__":
    try:
        main()
    except Exception as error:  # reported, never fatal
        print(f"could not check certificates ({type(error).__name__}); the build will say if one is in the way")
