"""Gmail SMTP ile davet maili gönderir."""
from __future__ import annotations

import html
import smtplib
from email.message import EmailMessage
from email.utils import formataddr
from pathlib import Path

TEMPLATE_DIR = Path(__file__).parent / "templates"


def render(template: str, values: dict) -> str:
    out = template
    for key, val in values.items():
        out = out.replace("{" + key + "}", str(val))
    return out


def load_template(custom_path: str = "") -> str:
    path = Path(custom_path) if custom_path else TEMPLATE_DIR / "davet.txt"
    return path.read_text(encoding="utf-8")


def build_message(sender: str, sender_name: str, to: str, subject: str, body: str) -> EmailMessage:
    msg = EmailMessage()
    msg["From"] = formataddr((sender_name, sender))
    msg["To"] = to
    msg["Subject"] = subject
    msg.set_content(body)
    linked = html.escape(body)
    import re
    linked = re.sub(r"(https?://[^\s<]+)", r'<a href="\1">\1</a>', linked)
    msg.add_alternative(
        f'<div style="font-family:Arial,sans-serif;font-size:15px;line-height:1.5">'
        f'{linked.replace(chr(10), "<br>")}</div>', subtype="html")
    return msg


class Mailer:
    def __init__(self, host: str, port: int, user: str, password: str):
        self.host, self.port, self.user, self.password = host, port, user, password
        self._smtp: smtplib.SMTP | None = None

    def __enter__(self):
        if self.port == 465:
            self._smtp = smtplib.SMTP_SSL(self.host, self.port, timeout=30)
        else:
            self._smtp = smtplib.SMTP(self.host, self.port, timeout=30)
            self._smtp.starttls()
        self._smtp.login(self.user, self.password)
        return self

    def __exit__(self, *exc):
        if self._smtp:
            try:
                self._smtp.quit()
            except smtplib.SMTPException:
                pass

    def send(self, msg: EmailMessage) -> None:
        assert self._smtp is not None, "Mailer 'with' bloğu içinde kullanılmalı"
        self._smtp.send_message(msg)
