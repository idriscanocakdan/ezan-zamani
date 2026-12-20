"""İşlenen e-postaların ve kaynak (yorum/DM) id'lerinin kaydı.

Repo public olduğu için kayıt repoya yazılmaz: GitHub Actions'ta Google Sheet,
kendi bilgisayarında JSON dosyası kullanılır.
"""
from __future__ import annotations

import json
import os
from datetime import datetime, timezone

HEADER = ["tarih", "email", "kaynak", "kullanici", "kaynak_id", "durum"]


def now_iso() -> str:
    return datetime.now(timezone.utc).astimezone().strftime("%Y-%m-%d %H:%M:%S")


class Store:
    emails: set[str]
    source_ids: set[str]

    def record(self, row: dict) -> None:  # pragma: no cover - arayüz
        raise NotImplementedError

    def mark_source(self, source_id: str) -> None:
        self.source_ids.add(source_id)

    def flush(self) -> None:
        pass


class JsonStore(Store):
    def __init__(self, path: str):
        self.path = path
        data = {"emails": [], "source_ids": [], "rows": []}
        if os.path.exists(path):
            with open(path, encoding="utf-8") as fh:
                data.update(json.load(fh))
        self.rows: list[dict] = data["rows"]
        self.emails = {e.lower() for e in data["emails"]}
        self.source_ids = set(data["source_ids"])

    def record(self, row: dict) -> None:
        self.rows.append(row)
        self.emails.add(row["email"])
        self.source_ids.add(row["kaynak_id"])

    def flush(self) -> None:
        tmp = self.path + ".tmp"
        with open(tmp, "w", encoding="utf-8") as fh:
            json.dump({"emails": sorted(self.emails), "source_ids": sorted(self.source_ids),
                       "rows": self.rows}, fh, ensure_ascii=False, indent=2)
        os.replace(tmp, self.path)


class SheetStore(Store):
    """Testers sekmesi: her satır bir tester. 'Kaynaklar' sekmesi: işlenmiş yorum/DM id'leri."""

    def __init__(self, api, sheet_id: str, tab: str = "Testers", sources_tab: str = "Kaynaklar"):
        self.api, self.sheet_id, self.tab, self.sources_tab = api, sheet_id, tab, sources_tab
        self._ensure_tabs()
        values = self._get(f"{tab}!A2:F")
        self.emails = {r[1].strip().lower() for r in values if len(r) > 1 and r[1].strip()}
        ids = {r[4] for r in values if len(r) > 4}
        ids |= {r[0] for r in self._get(f"{sources_tab}!A2:A") if r}
        self.source_ids = ids
        self._new_sources: list[str] = []

    def _get(self, rng: str) -> list[list[str]]:
        res = self.api.spreadsheets().values().get(spreadsheetId=self.sheet_id, range=rng).execute()
        return res.get("values", [])

    def _append(self, rng: str, rows: list[list[str]]) -> None:
        self.api.spreadsheets().values().append(
            spreadsheetId=self.sheet_id, range=rng, valueInputOption="RAW",
            insertDataOption="INSERT_ROWS", body={"values": rows}).execute()

    def _ensure_tabs(self) -> None:
        meta = self.api.spreadsheets().get(spreadsheetId=self.sheet_id).execute()
        existing = {s["properties"]["title"] for s in meta.get("sheets", [])}
        missing = [t for t in (self.tab, self.sources_tab) if t not in existing]
        if missing:
            self.api.spreadsheets().batchUpdate(spreadsheetId=self.sheet_id, body={
                "requests": [{"addSheet": {"properties": {"title": t}}} for t in missing]}).execute()
        if self.tab in missing:
            self._append(f"{self.tab}!A1", [HEADER])
        if self.sources_tab in missing:
            self._append(f"{self.sources_tab}!A1", [["kaynak_id", "tarih"]])

    def record(self, row: dict) -> None:
        self._append(f"{self.tab}!A1", [[row[h] for h in HEADER]])
        self.emails.add(row["email"])
        self.source_ids.add(row["kaynak_id"])

    def mark_source(self, source_id: str) -> None:
        if source_id not in self.source_ids:
            self.source_ids.add(source_id)
            self._new_sources.append(source_id)

    def flush(self) -> None:
        if self._new_sources:
            ts = now_iso()
            self._append(f"{self.sources_tab}!A1", [[s, ts] for s in self._new_sources])
            self._new_sources = []
