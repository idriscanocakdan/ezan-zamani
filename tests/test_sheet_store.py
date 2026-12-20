from tester_automation.store import SheetStore


class _Req:
    def __init__(self, fn):
        self.fn = fn

    def execute(self):
        return self.fn()


class FakeSheets:
    def __init__(self):
        self.tabs = {}

    def spreadsheets(self):
        return self

    def values(self):
        return self

    def get(self, spreadsheetId, range=None):
        if range is None:
            return _Req(lambda: {"sheets": [{"properties": {"title": t}} for t in self.tabs]})
        tab, cells = range.split("!")
        start = 1 if cells.startswith("A2") else 0
        return _Req(lambda: {"values": self.tabs.get(tab, [])[start:]})

    def batchUpdate(self, spreadsheetId, body):
        def run():
            for r in body["requests"]:
                self.tabs[r["addSheet"]["properties"]["title"]] = []
        return _Req(run)

    def append(self, spreadsheetId, range, valueInputOption, insertDataOption, body):
        tab = range.split("!")[0]
        return _Req(lambda: self.tabs[tab].extend(body["values"]))


def test_sheet_store_roundtrip():
    api = FakeSheets()
    s = SheetStore(api, "id")
    assert api.tabs["Testers"][0][1] == "email"
    s.record({"tarih": "t", "email": "a@b.com", "kaynak": "dm", "kullanici": "u", "kaynak_id": "m1", "durum": "ok"})
    s.mark_source("c9")
    s.flush()
    s2 = SheetStore(api, "id")
    assert s2.emails == {"a@b.com"}
    assert {"m1", "c9"} <= s2.source_ids
