#!/usr/bin/env python3
"""Verify and re-pin cask SHA256s.

Why this exists as its own script (and why the workflow runs it daily):

`update-casks.yml` only commits when the upstream *version* changes. Upstreams
that rebuild and re-upload the artifact under the SAME version tag leave a stale
sha256 behind with no version bump, so `brew bundle` starts failing with
"Cask reports different checksum" until someone re-hashes by hand. nuvio-desktop
and aerion have both been rebuilt upstream like that.

The old safety net (`verify-cask-shas.yml`) kept a hand-written matrix of
affected casks. That matrix duplicated `update-casks.yml`, drifted from it, and
silently skipped every cask that was not listed. This script instead reads each
cask file as the source of truth: the version and the asset URLs are already
written there, so the check needs no second list to maintain.

What it refuses to do, so it can never corrupt a cask:
  * casks with `sha256 :no_check` (nightly builds) are skipped
  * casks without a literal `version "..."` (`version :latest`) are skipped
  * URLs that are not direct assets (no .dmg/.zip/.pkg/... suffix — e.g. GitHub
    `releases/latest`, lewitt's `/latest` landing page) are ignored
  * a cask is only touched when the number of literal sha256 values equals the
    number of asset URLs, so the pairing is unambiguous
  * a download that fails, or whose body is empty, never produces a rewrite
  * a cask whose asset url carries a version other than the pinned one is refused
    outright, because re-hashing a stale url is self-certifying — see
    url_version_drift() for the netbird-gui case that motivated it

The pairing is positional: casks list the arm64 block then the intel block, each
with its own sha256 and url, so the Nth sha pairs with the Nth asset URL.

`set` exists because update-casks.yml used to rewrite version/sha/url with
`sed` patterns that assumed single-line, no-`verified:` call syntax — see that
function's docstring for the two real failures that caused.
"""

from __future__ import annotations

import glob
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile

CASK_GLOB = "Casks/*.rb"

# `sha256("...")`, `sha256 "..."` and the same for url — the tap uses both styles.
SHA_RE = re.compile(r'sha256\(?\s*"([0-9a-f]{64})"\s*\)?')
URL_RE = re.compile(r'url\(?\s*"([^"]+)"\s*\)?')
VERSION_RE = re.compile(r'version\(?\s*"([^"]+)"')
NO_CHECK_RE = re.compile(r"sha256\s+:no_check")

ASSET_RE = re.compile(r"\.(dmg|zip|pkg|tgz|tar\.gz|tar\.xz|tar\.bz2|exe)$", re.I)

# A version-looking segment inside an asset url: `v0.84.1`, `V2.3.0`, `0.84.1`.
# At least one dot is required, so repo names carrying digits (gtk3, project 488)
# and single-number tokens never read as a version.
URL_VERSION_RE = re.compile(r"[vV]?\d+(?:\.\d+)+(?:[-+][0-9A-Za-z.]+)?")

# sha256 of an empty body — a truncated download must never be recorded as a pin.
EMPTY_SHA = hashlib.sha256(b"").hexdigest()


def parse(path: str) -> dict:
    """Extract the pinned version, sha256 values and asset URLs in file order."""
    src = open(path, encoding="utf-8").read()
    version_match = VERSION_RE.search(src)
    version = version_match.group(1) if version_match else None
    urls = [
        u.replace("#{version}", version or "") for u in URL_RE.findall(src)
    ]
    return {
        "source": src,
        "version": version,
        "no_check": bool(NO_CHECK_RE.search(src)),
        "shas": SHA_RE.findall(src),
        "assets": [u for u in urls if ASSET_RE.search(u)],
    }


def skippable(parsed: dict) -> str | None:
    """Return a reason when a cask must be left alone, else None."""
    if parsed["no_check"]:
        return "sha256 :no_check"
    if not parsed["version"]:
        return "no literal version"
    if not parsed["shas"]:
        return "no literal sha256"
    if not parsed["assets"]:
        return "no direct asset url"
    if len(parsed["shas"]) != len(parsed["assets"]):
        return (
            f"{len(parsed['shas'])} sha256 vs {len(parsed['assets'])} asset url "
            "— pairing ambiguous"
        )
    return None


def download_sha(url: str) -> str | None:
    """sha256 of the body at url, or None when the download is unusable."""
    result = subprocess.run(
        # Bounded and retried on every error class: a 155 MB GitHub release
        # asset (pythonscad) hung the runner for ~16 min because --retry alone
        # does not cover http2 stream errors and nothing capped the transfer.
        [
            "curl", "-fsSL",
            "--retry", "5",
            "--retry-all-errors",
            "--retry-delay", "5",
            "--connect-timeout", "20",
            "--max-time", "600",
            url,
        ],
        capture_output=True,
    )
    if result.returncode != 0:
        print(f"    download failed (curl exit {result.returncode})")
        return None
    digest = hashlib.sha256(result.stdout).hexdigest()
    if digest == EMPTY_SHA:
        print("    download empty")
        return None
    return digest


def cmd_discover() -> int:
    """Emit the workflow matrix for casks that pin a verifiable sha256."""
    include = []
    for path in sorted(glob.glob(CASK_GLOB)):
        parsed = parse(path)
        if skippable(parsed):
            continue
        include.append({"name": os.path.basename(path)[:-3], "file": path})

    matrix = json.dumps({"include": include})
    print(f"discovered {len(include)} cask(s) with pinned sha256")
    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as fh:
            fh.write(f"matrix={matrix}\n")
            fh.write(f"count={len(include)}\n")
    else:
        print(matrix)
    return 0


def url_version_drift(parsed: dict) -> list[str]:
    """Report asset urls whose embedded version disagrees with the pinned one.

    sha256 verification cannot catch this, and that is the whole point: `verify`
    re-hashes whatever the url points at, so a stale url is *self-certifying*. It
    stays green while `version` claims a build the cask has not served since.

    Real case (2026-12-06, netbird-gui): `version "0.84.1"` with both urls still on
    `v0.81.3`, because update-casks.yml's dual_arch branch passed version and both
    hashes but no url. The nightly job rewrote the sha256s to match the OLD asset
    and printed `sha256 ok` for weeks; brew meanwhile refused the download on every
    host (`reports different checksum`). Three `update to 0.84.x` commits, zero
    installs.

    Tolerance is deliberate, because a url is not required to carry the version:
      * a url with no version-like segment (`OpenMessage.dmg`) is fine
      * a prefix is fine, so a re-hosted build works: version
        `1.1.2-606-gf64848c73` against url `v1.1.2`
    """
    version = parsed["version"]
    problems: list[str] = []
    for url in parsed["assets"]:
        for found in URL_VERSION_RE.findall(url):
            token = found.lstrip("vV")
            if token == version:
                continue
            if version.startswith(token) or token.startswith(version):
                continue
            problems.append(f"{url} carries {token} but the cask pins {version}")
            break
    return problems


def cmd_verify(path: str, apply: bool) -> int:
    """Check one cask, rewriting stale sha256 values when --apply is given."""
    name = os.path.basename(path)[:-3]
    parsed = parse(path)
    reason = skippable(parsed)
    if reason:
        print(f"{name}: skipped ({reason})")
        return 0

    print(f"{name}: {parsed['version']} — checking {len(parsed['assets'])} asset(s)")

    # Before downloading anything: a url that has drifted from the pinned version
    # makes the sha comparison meaningless, and --apply would then bless the stale
    # asset. Refuse to touch the file and fail the job so a human sees it.
    drift = url_version_drift(parsed)
    if drift:
        for problem in drift:
            print(f"  version drift: {problem}")
        print(f"{name}: stale url — refusing to re-hash (fix the url first)")
        return 1

    replacements: list[tuple[int, int, str]] = []
    stale = 0

    # Pair by position, then rewrite in reverse so earlier offsets stay valid.
    for match, url in zip(SHA_RE.finditer(parsed["source"]), parsed["assets"]):
        print(f"  {url}")
        actual = download_sha(url)
        if actual is None:
            continue
        if actual == match.group(1):
            print("    sha256 ok")
            continue
        stale += 1
        print(f"    sha256 stale: {match.group(1)} -> {actual}")
        replacements.append((match.start(1), match.end(1), actual))

    if not stale:
        return 0

    if not apply:
        print(f"{name}: {stale} stale sha256 (dry run — nothing written)")
        return 0

    updated = parsed["source"]
    for start, end, value in reversed(replacements):
        updated = updated[:start] + value + updated[end:]
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(updated)
    print(f"{name}: rewrote {stale} sha256 value(s)")

    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as fh:
            fh.write("changed=true\n")
    return 0


def cmd_set(path: str, version: str | None, sha: str | None,
            sha_intel: str | None, url: str | None,
            url_intel: str | None = None) -> int:
    """Rewrite a cask's version / sha256 / url regardless of formatting.

    update-casks.yml used `sed 's|sha256(\".*\")|...|'` and
    `sed 's@url(\"[^\"]*\")@...@'`, which silently match nothing when the cask
    wraps those calls over several lines or passes `verified:`. Two real
    failures came from that: librewolf's `sha256(\n "..."\n)` was never
    re-hashed on a bump, and bambu-studio-beta's version moved while its url
    stayed on the old asset, so the cask 404'd. This does the rewrite on the
    parsed value instead, so formatting cannot defeat it.

    --url-intel exists because the dual_arch branch of update-casks.yml passed
    the version and both hashes but NO url at all, so every netbird-gui bump
    moved the shas forward while both urls stayed on v0.81.3 — the cask claimed
    0.84.1 and installed 0.81.3. Asset URLs are selected positionally (same rule
    as `verify`), so a second url cannot hit `homepage` or a livecheck url.
    """
    src = open(path, encoding="utf-8").read()
    replacements: list[tuple[int, int, str]] = []

    if version:
        match = VERSION_RE.search(src)
        if not match:
            print(f"{path}: no literal version to set")
            return 1
        replacements.append((match.start(1), match.end(1), version))

    url_values = [url] if url else []
    if url_intel:
        url_values.append(url_intel)
    if url_values:
        # Asset urls only, in file order — mirrors parse()/verify so the Nth url
        # is the same one the Nth sha256 belongs to.
        asset_matches = [
            match for match in URL_RE.finditer(src)
            if ASSET_RE.search(match.group(1))
        ]
        for index, value in enumerate(url_values):
            if len(asset_matches) <= index:
                print(f"{path}: no asset url #{index + 1} to set")
                return 1
            match = asset_matches[index]
            replacements.append((match.start(1), match.end(1), value))

    sha_values = [sha] if sha else []
    if sha_intel:
        sha_values.append(sha_intel)
    for index, value in enumerate(sha_values):
        matches = list(SHA_RE.finditer(src))
        if len(matches) <= index:
            print(f"{path}: no sha256 #{index + 1} to set")
            return 1
        match = matches[index]
        replacements.append((match.start(1), match.end(1), value))

    if not replacements:
        print(f"{path}: nothing to set")
        return 1

    # Apply in reverse so earlier offsets stay valid.
    for start, end, value in sorted(replacements, reverse=True):
        src = src[:start] + value + src[end:]
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(src)
    print(f"{os.path.basename(path)}: set " + ", ".join(
        filter(None, [f"version={version}" if version else None,
                      f"url={url}" if url else None,
                      f"url_intel={url_intel}" if url_intel else None,
                      f"sha256={sha}" if sha else None,
                      f"sha256_intel={sha_intel}" if sha_intel else None])))
    return 0


def cmd_drift() -> int:
    """Report version/url drift across every cask, with no downloads."""
    bad = 0
    for path in sorted(glob.glob(CASK_GLOB)):
        parsed = parse(path)
        if skippable(parsed):
            continue
        problems = url_version_drift(parsed)
        if not problems:
            continue
        bad += 1
        print(f"{os.path.basename(path)}: version {parsed['version']}")
        for problem in problems:
            print(f"  {problem}")
    print(f"drift: {bad} cask(s) with a url that disagrees with its version")
    return 1 if bad else 0


def cmd_self_test() -> int:
    """Fixtures for the url/version guard. No network, no real casks touched."""
    cases = [
        # name, cask body, expected number of drift reports
        (
            "netbird-gui 0.84.1 with v0.81.3 urls (the 2026-12-06 breakage)",
            'cask "x" do\n  version "0.84.1"\n  if Hardware::CPU.arm?\n'
            '    url "https://e.test/v0.81.3/ui_0.81.3_arm64.zip"\n'
            '    sha256 "%s"\n  else\n'
            '    url "https://e.test/v0.81.3/ui_0.81.3_amd64.zip"\n'
            '    sha256 "%s"\n  end\nend\n' % ("a" * 64, "b" * 64),
            2,
        ),
        (
            "url carries the pinned version",
            'cask "x" do\n  version "0.84.1"\n'
            '  url "https://e.test/v0.84.1/ui_0.84.1.zip"\n  sha256 "%s"\n'
            'end\n' % ("c" * 64),
            0,
        ),
        (
            "no version in the url (OpenMessage.dmg) is not drift",
            'cask "x" do\n  version "1.2.3"\n'
            '  url "https://e.test/OpenMessage.dmg"\n  sha256 "%s"\n'
            'end\n' % ("d" * 64),
            0,
        ),
        (
            "re-hosted build: version 1.1.2-606-gabc vs url v1.1.2 is fine",
            'cask "x" do\n  version "1.1.2-606-gf64848c73"\n'
            '  url "https://e.test/releases/v1.1.2/PythonSCAD-v1.1.2.dmg"\n'
            '  sha256 "%s"\nend\n' % ("e" * 64),
            0,
        ),
        (
            "#{version} templating resolves before the check",
            'cask "x" do\n  version "2.3.0"\n'
            '  url "https://e.test/v#{version}/App-v#{version}.dmg"\n'
            '  sha256 "%s"\nend\n' % ("f" * 64),
            0,
        ),
        (
            "repo name with digits is not a version (gtk3 / 488)",
            'cask "x" do\n  version "3.0.0"\n'
            '  url "https://e.test/projects/488/gtk3/App-3.0.0.zip"\n'
            '  sha256 "%s"\nend\n' % ("1" * 64),
            0,
        ),
    ]

    failures = 0
    for label, body, expected in cases:
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "fixture.rb")
            with open(path, "w", encoding="utf-8") as fh:
                fh.write(body)
            found = url_version_drift(parse(path))
        status = "ok" if len(found) == expected else "FAIL"
        if status == "FAIL":
            failures += 1
        print(f"  [{status}] {label}: {len(found)} drift(s), expected {expected}")
        if failures and status == "FAIL":
            for problem in found:
                print(f"         {problem}")

    print(
        f"self-test {'OK' if not failures else 'FAILED'} "
        f"({len(cases)} fixtures, {failures} failures)"
    )
    return 0 if not failures else 1


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        print(__doc__)
        return 2
    command = argv[1]
    if command == "self-test":
        return cmd_self_test()
    if command == "drift":
        return cmd_drift()
    if command == "discover":
        return cmd_discover()
    if command == "verify" and len(argv) >= 3:
        return cmd_verify(argv[2], apply="--apply" in argv[3:])
    if command == "set" and len(argv) >= 3:
        flags = argv[3:]
        values = {}
        for flag in ("--version", "--sha", "--sha-intel", "--url", "--url-intel"):
            if flag in flags:
                values[flag] = flags[flags.index(flag) + 1]
        return cmd_set(
            argv[2],
            values.get("--version"),
            values.get("--sha"),
            values.get("--sha-intel"),
            values.get("--url"),
            values.get("--url-intel"),
        )
    print(f"unknown arguments: {' '.join(argv[1:])}")
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
