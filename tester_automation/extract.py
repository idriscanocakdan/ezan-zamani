"""Metinden e-posta adresi çıkarma."""
from __future__ import annotations

import re

# Instagram'da insanlar bazen "isim (at) gmail.com" veya "isim @ gmail . com" yazıyor.
_AT_VARIANTS = re.compile(r"\s*(?:\(at\)|\[at\]|\{at\}|\s@\s|＠)\s*", re.IGNORECASE)
_DOT_VARIANTS = re.compile(r"\s*(?:\(dot\)|\[dot\]|\(nokta\)|\[nokta\])\s*", re.IGNORECASE)
_SPACED_DOMAIN = re.compile(r"@\s*([a-z0-9-]+)\s*\.\s*(com|net|org|edu|tr|co)\b", re.IGNORECASE)
_EMAIL = re.compile(r"[a-z0-9._%+-]+@[a-z0-9-]+(?:\.[a-z0-9-]+)*\.[a-z]{2,}", re.IGNORECASE)

# Sık yapılan yazım hataları
_DOMAIN_FIXES = {
    "gmail.con": "gmail.com",
    "gmail.co": "gmail.com",
    "gmial.com": "gmail.com",
    "gmai.com": "gmail.com",
    "gamil.com": "gmail.com",
    "gmail.comm": "gmail.com",
    "hotmail.con": "hotmail.com",
    "hotmial.com": "hotmail.com",
}


def _normalize(text: str) -> str:
    text = _AT_VARIANTS.sub("@", text)
    text = _DOT_VARIANTS.sub(".", text)
    text = _SPACED_DOMAIN.sub(lambda m: f"@{m.group(1)}.{m.group(2)}", text)
    return text


def extract_emails(text: str | None) -> list[str]:
    """Metindeki tekil e-posta adreslerini küçük harfle, sırasıyla döndürür."""
    if not text:
        return []
    found: list[str] = []
    for raw in _EMAIL.findall(_normalize(text)):
        email = raw.lower().strip(".")
        local, _, domain = email.partition("@")
        domain = _DOMAIN_FIXES.get(domain, domain)
        email = f"{local}@{domain}"
        if email not in found:
            found.append(email)
    return found
