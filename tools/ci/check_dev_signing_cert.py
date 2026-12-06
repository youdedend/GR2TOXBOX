#!/usr/bin/env python3
# SPDX-FileCopyrightText: Copyright 2026 GR2toXBOX contributors
# SPDX-License-Identifier: GPL-2.0-or-later
"""Verifies the committed Xbox Dev Mode signing certificate.

Why this exists. The Xbox package is signed with the certificate committed at
``xbox/dev-signing.pfx``, because every build has to be signed by the same
certificate: a package signed by a different one is not an update of the
installed package, so the console makes the user uninstall first, and
uninstalling wipes LocalState -- their save data.

Two things about that file can silently break the Windows job, and both are
cheap to check here instead of at the end of a 25-minute build:

* the PKCS#12 has to use the legacy encryption Windows reads. OpenSSL 3
  exports AES-256 with a SHA-256 MAC by default, and .NET then fails to import
  the file with "The specified network password is not correct" -- an error
  that looks like a wrong password and is not one;
* the subject has to equal the manifest's ``Identity Publisher``, the
  certificate needs the Code Signing EKU, and it has to be inside its validity
  window.

The algorithms are read straight out of the DER rather than out of
``openssl pkcs12 -info`` text: that text differs between OpenSSL versions, and
a guard that fails because a runner image upgraded OpenSSL is worse than no
guard at all.

Every failure is reported as a workflow annotation, because the log of a
failed job is not always downloadable.
"""

from __future__ import annotations

import datetime as dt
import re
import subprocess
import sys

PFX = "xbox/dev-signing.pfx"
PASSWORD = "devmode"
# Must equal Identity Publisher in uwp/Package.appxmanifest.
SUBJECT = "CN=GR2toXBOX Dev Mode"

# pbeWithSHA1And3-KeyTripleDES-CBC: the PKCS#12 PBE that Windows reads.
OID_PBE_SHA1_3DES = "1.2.840.113549.1.12.1.3"
# SHA-1: the PKCS#12 MAC digest that Windows reads.
OID_SHA1 = "1.3.14.3.2.26"
# Anything under the NIST AES arc or the SHA-2 arc means the file was exported
# with OpenSSL 3 defaults, which Windows cannot import.
MODERN_ARCS = ("2.16.840.1.101.3.4.1", "2.16.840.1.101.3.4.2")

TITLE = "Dev Mode certificate"


def annotate(level: str, message: str) -> None:
    """Emits a one-line workflow annotation (and the same text for a human)."""
    flat = " ".join(message.splitlines()).strip()
    print(f"::{level} title={TITLE}::{flat}")


def fail(message: str) -> None:
    annotate("error", message)
    sys.exit(1)


def decode_oid(raw: bytes) -> str:
    """Decodes an ASN.1 OBJECT IDENTIFIER's contents octets to dotted form."""
    if not raw:
        return ""
    parts = [str(raw[0] // 40), str(raw[0] % 40)]
    value = 0
    for byte in raw[1:]:
        value = (value << 7) | (byte & 0x7F)
        if not byte & 0x80:
            parts.append(str(value))
            value = 0
    return ".".join(parts)


def read_tlv(der: bytes, pos: int, end: int) -> tuple[int, int, int] | None:
    """Reads one TLV at ``pos``; returns (tag, value start, value end).

    None when the header is truncated or runs past ``end``.
    """
    if pos >= end:
        return None
    tag = der[pos]
    pos += 1
    if tag & 0x1F == 0x1F:
        # High-tag-number form: skip the base-128 tag bytes.
        while pos < end and der[pos] & 0x80:
            pos += 1
        pos += 1
    if pos >= end:
        return None
    length = der[pos]
    pos += 1
    if length & 0x80:
        count = length & 0x7F
        if count == 0 or pos + count > end:
            return None
        length = int.from_bytes(der[pos : pos + count], "big")
        pos += count
    stop = pos + length
    if stop > end:
        return None
    return tag, pos, stop


def is_der(der: bytes, start: int, end: int) -> bool:
    """True when ``der[start:end]`` is exactly one TLV, with nothing left over."""
    tlv = read_tlv(der, start, end)
    return tlv is not None and tlv[2] == end


def collect_oids(der: bytes, start: int, end: int, out: list[str], depth: int = 0) -> None:
    """Walks a DER TLV tree and appends every OBJECT IDENTIFIER it contains.

    Only the shape matters here. The algorithm identifiers this check is about
    sit in the clear: the PKCS#12 stores its safe bags inside an OCTET STRING
    that carries DER (the authSafe), and each bag's encryption algorithm and
    the MAC's digest algorithm are named there. The encrypted contents
    themselves are context-tagged, so they are never descended into.
    """
    if depth > 64:
        fail("The PKCS#12 structure is nested too deeply to be real.")
    pos = start
    while pos < end:
        tlv = read_tlv(der, pos, end)
        if tlv is None:
            fail("The PKCS#12 structure is truncated or has an invalid length.")
        tag, value, stop = tlv
        if tag == 0x06:
            out.append(decode_oid(der[value:stop]))
        elif tag & 0x20:
            collect_oids(der, value, stop, out, depth + 1)
        elif tag == 0x04 and is_der(der, value, stop):
            # An OCTET STRING can carry DER. Descend only when its contents are
            # exactly one TLV, so arbitrary bytes are never mistaken for a tree.
            collect_oids(der, value, stop, out, depth + 1)
        pos = stop


def run_openssl(args: list[str], stdin: bytes = b"") -> bytes:
    try:
        done = subprocess.run(args, input=stdin, check=True, capture_output=True)
    except FileNotFoundError:
        fail("openssl is not installed, so the certificate could not be parsed.")
    except subprocess.CalledProcessError as error:
        stderr = error.stderr.decode(errors="replace").strip()
        fail(f"openssl failed on {' '.join(args[:3])}: {stderr or error}")
    return done.stdout


def parse_date(text: str, field: str) -> dt.datetime:
    match = re.search(rf"^{field}=(.*)$", text, re.MULTILINE)
    if not match:
        fail(f"openssl printed no {field} for the certificate.")
    try:
        # e.g. "Jan  1 00:00:00 2024 GMT"
        parsed = dt.datetime.strptime(match.group(1).strip(), "%b %d %H:%M:%S %Y %Z")
    except ValueError:
        fail(f"Could not read the certificate's {field}: {match.group(1)!r}")
    return parsed.replace(tzinfo=dt.timezone.utc)


def main() -> int:
    try:
        with open(PFX, "rb") as handle:
            der = handle.read()
    except OSError as error:
        fail(f"{PFX} cannot be read: {error}")
    if not der:
        fail(f"{PFX} is empty. The Xbox package is signed with this certificate; "
             "without it every build would need a new certificate, which the "
             "console will not install over the previous one.")

    oids: list[str] = []
    collect_oids(der, 0, len(der), oids)

    modern = sorted({oid for oid in oids if oid.startswith(MODERN_ARCS)})
    if modern:
        fail(f"{PFX} uses a modern algorithm ({', '.join(modern)}). Windows cannot "
             "import that: re-export it with -certpbe PBE-SHA1-3DES -keypbe "
             "PBE-SHA1-3DES -macalg sha1.")
    pbe_count = oids.count(OID_PBE_SHA1_3DES)
    if pbe_count < 2:
        fail(f"Both the certificate bag and the key bag must be encrypted with "
             f"PBE-SHA1-3DES ({OID_PBE_SHA1_3DES}); found {pbe_count}.")
    if OID_SHA1 not in oids:
        fail(f"The PKCS#12 MAC is not SHA-1 ({OID_SHA1}), which Windows requires.")

    pem = run_openssl(
        ["openssl", "pkcs12", "-in", PFX, "-passin", f"pass:{PASSWORD}", "-nokeys", "-clcerts"]
    )
    text = run_openssl(
        [
            "openssl", "x509", "-noout", "-subject", "-nameopt", "RFC2253",
            "-dates", "-ext", "extendedKeyUsage", "-fingerprint", "-sha256",
        ],
        pem,
    ).decode(errors="replace")

    subject = re.search(r"^subject=(.*)$", text, re.MULTILINE)
    if not subject or subject.group(1).strip() != SUBJECT:
        fail(f"The certificate's subject is {subject.group(1).strip() if subject else '?'!r}; "
             f"the manifest's Identity Publisher is {SUBJECT!r}, and a package whose "
             "signer does not match it will not deploy.")
    if "Code Signing" not in text:
        fail("The certificate has no Code Signing extended key usage, so the "
             "signature would not be an Authenticode signature.")

    now = dt.datetime.now(dt.timezone.utc)
    not_before = parse_date(text, "notBefore")
    not_after = parse_date(text, "notAfter")
    if not_before > now or not_after < now:
        fail(f"The certificate is outside its validity window ({not_before} .. {not_after}); "
             "the console rejects a package signed with it.")

    fingerprint = re.search(r"^(?:sha256 )?Fingerprint=(.*)$", text, re.MULTILINE)
    annotate(
        "notice",
        f"{PFX} is the Dev Mode signer: {SUBJECT}, "
        f"{fingerprint.group(1).strip() if fingerprint else 'fingerprint unknown'}, "
        f"valid {not_before.date()} .. {not_after.date()}, Code Signing EKU, "
        f"PBE-SHA1-3DES x{pbe_count}, SHA-1 MAC.",
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
