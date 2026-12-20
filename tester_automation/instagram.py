"""Instagram Graph API (Instagram Login) istemcisi: yorumlar ve DM'ler."""
from __future__ import annotations

import logging
from dataclasses import dataclass
from typing import Iterator

import requests

log = logging.getLogger(__name__)
BASE = "https://graph.instagram.com"


@dataclass
class Source:
    kind: str          # "comment" veya "dm"
    id: str            # yorum ya da mesaj id'si
    username: str
    text: str
    timestamp: str
    sender_id: str = ""  # DM yanıtı için
    media_id: str = ""


class InstagramClient:
    def __init__(self, token: str, version: str = "v21.0", session: requests.Session | None = None):
        self.token = token
        self.version = version
        self.http = session or requests.Session()
        self._me: dict | None = None

    # --- düşük seviye ---
    def _url(self, path: str) -> str:
        return path if path.startswith("http") else f"{BASE}/{self.version}/{path.lstrip('/')}"

    def get(self, path: str, **params) -> dict:
        params["access_token"] = self.token
        resp = self.http.get(self._url(path), params=params, timeout=30)
        if resp.status_code >= 400:
            raise RuntimeError(f"Instagram API hatası {resp.status_code}: {resp.text[:500]}")
        return resp.json()

    def post(self, path: str, **data) -> dict:
        data["access_token"] = self.token
        resp = self.http.post(self._url(path), data=data, timeout=30)
        if resp.status_code >= 400:
            raise RuntimeError(f"Instagram API hatası {resp.status_code}: {resp.text[:500]}")
        return resp.json()

    def paginate(self, path: str, max_pages: int = 5, **params) -> Iterator[dict]:
        data = self.get(path, **params)
        for _ in range(max_pages):
            yield from data.get("data", [])
            nxt = data.get("paging", {}).get("next")
            if not nxt:
                return
            resp = self.http.get(nxt, timeout=30)
            resp.raise_for_status()
            data = resp.json()

    # --- yüksek seviye ---
    @property
    def me(self) -> dict:
        if self._me is None:
            self._me = self.get("me", fields="user_id,username")
        return self._me

    def comments(self, media_limit: int = 15) -> Iterator[Source]:
        own = self.me.get("username", "").lower()
        media = self.get("me/media", fields="id,timestamp", limit=media_limit).get("data", [])
        for m in media:
            fields = "id,text,username,timestamp,replies{id,text,username,timestamp}"
            for c in self.paginate(f"{m['id']}/comments", fields=fields, limit=50):
                for item in [c, *c.get("replies", {}).get("data", [])]:
                    if item.get("username", "").lower() == own:
                        continue
                    yield Source("comment", item["id"], item.get("username", ""),
                                 item.get("text", ""), item.get("timestamp", ""), media_id=m["id"])

    def direct_messages(self, conv_limit: int = 25) -> Iterator[Source]:
        own = self.me.get("username", "").lower()
        fields = "id,updated_time,messages.limit(20){id,message,from,created_time}"
        convs = self.get("me/conversations", platform="instagram", fields=fields, limit=conv_limit)
        for conv in convs.get("data", []):
            for msg in conv.get("messages", {}).get("data", []):
                sender = msg.get("from", {}) or {}
                if sender.get("username", "").lower() == own:
                    continue
                yield Source("dm", msg["id"], sender.get("username", ""), msg.get("message", ""),
                             msg.get("created_time", ""), sender_id=sender.get("id", ""))

    def hide_comment(self, comment_id: str) -> None:
        self.post(comment_id, hide="true")

    def reply_comment(self, comment_id: str, text: str) -> None:
        self.post(f"{comment_id}/replies", message=text)

    def send_dm(self, recipient_id: str, text: str) -> None:
        resp = self.http.post(
            self._url("me/messages"),
            json={"recipient": {"id": recipient_id}, "message": {"text": text}},
            headers={"Authorization": f"Bearer {self.token}"},
            timeout=30,
        )
        if resp.status_code >= 400:
            raise RuntimeError(f"DM gönderilemedi {resp.status_code}: {resp.text[:300]}")

    def refresh_token(self) -> dict:
        """Uzun ömürlü token'ı 60 gün daha uzatır (token en az 24 saatlik olmalı)."""
        resp = self.http.get(f"{BASE}/refresh_access_token",
                             params={"grant_type": "ig_refresh_token", "access_token": self.token},
                             timeout=30)
        resp.raise_for_status()
        return resp.json()
