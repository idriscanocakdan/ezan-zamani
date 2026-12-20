import json

from tester_automation import main as m
from tester_automation.config import Config
from tester_automation.instagram import Source


class FakeIG:
    def __init__(self, *a, **k):
        self.me = {"username": "idriscanocakdan"}
        self.replies = []

    def comments(self, limit):
        return [Source("comment", "c1", "ali", "beni de ekle ali@gmail.com", "2026-12-01"),
                Source("comment", "c2", "veli", "çok güzel", "2026-12-02")]

    def direct_messages(self):
        return [Source("dm", "d1", "ayse", "ayse (at) gmail.com", "2026-12-03", sender_id="99"),
                Source("dm", "d2", "ali2", "ALI@gmail.com tekrar", "2026-12-04", sender_id="98")]

    def reply_comment(self, cid, text):
        self.replies.append(("comment", cid, text))

    def hide_comment(self, cid):
        self.replies.append(("hide", cid))

    def send_dm(self, rid, text):
        self.replies.append(("dm", rid, text))


class FakeMailer:
    sent = []

    def __init__(self, *a):
        pass

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        pass

    def send(self, msg):
        FakeMailer.sent.append(msg)


def make_cfg(tmp_path):
    cfg = Config()
    cfg.ig_access_token = "x"
    cfg.play_package_name = "com.ornek.ezan"
    cfg.group_mode = "join_link"
    cfg.google_group_join_url = "https://groups.google.com/g/ezan-test"
    cfg.state_backend = "json"
    cfg.state_file = str(tmp_path / "state.json")
    cfg.smtp_user = "ben@gmail.com"
    cfg.smtp_password = "p"
    cfg.ig_dm_reply = "Mailini gönderdim @{username}"
    cfg.ig_hide_email_comments = True
    cfg.dry_run = False
    return cfg


def test_full_flow(tmp_path, monkeypatch):
    fake = FakeIG()
    monkeypatch.setattr(m, "InstagramClient", lambda *a, **k: fake)
    monkeypatch.setattr(m, "Mailer", FakeMailer)
    FakeMailer.sent = []
    cfg = make_cfg(tmp_path)

    assert m.run(cfg) == 0
    to = [msg["To"] for msg in FakeMailer.sent]
    assert to == ["ali@gmail.com", "ayse@gmail.com"]  # ALI@gmail.com tekrar gönderilmez
    body = FakeMailer.sent[0].get_body(("plain",)).get_content()
    assert "https://play.google.com/apps/testing/com.ornek.ezan" in body
    assert "https://groups.google.com/g/ezan-test" in body
    assert "@ali" in body
    assert ("hide", "c1") in fake.replies
    assert ("dm", "99", "Mailini gönderdim @ayse") in fake.replies

    state = json.loads((tmp_path / "state.json").read_text())
    assert set(state["emails"]) == {"ali@gmail.com", "ayse@gmail.com"}
    assert {"c1", "c2", "d1", "d2"} <= set(state["source_ids"])

    # ikinci çalıştırma: hiçbir şey gönderilmez
    FakeMailer.sent = []
    assert m.run(make_cfg(tmp_path)) == 0
    assert FakeMailer.sent == []


def test_dry_run_sends_nothing(tmp_path, monkeypatch):
    monkeypatch.setattr(m, "InstagramClient", lambda *a, **k: FakeIG())
    monkeypatch.setattr(m, "Mailer", FakeMailer)
    FakeMailer.sent = []
    cfg = make_cfg(tmp_path)
    cfg.dry_run = True
    assert m.run(cfg) == 0
    assert FakeMailer.sent == []
    assert not (tmp_path / "state.json").exists()


def test_validation(tmp_path):
    cfg = make_cfg(tmp_path)
    cfg.google_group_join_url = ""
    assert m.run(cfg) == 2
