"""Tüm ayarlar ortam değişkenlerinden okunur (GitHub Secrets / .env)."""
from __future__ import annotations

import os
from dataclasses import dataclass, field


def _env(name: str, default: str = "") -> str:
    return os.environ.get(name, default).strip()


def _flag(name: str, default: bool = False) -> bool:
    raw = os.environ.get(name)
    if raw is None or raw.strip() == "":
        return default
    return raw.strip().lower() in {"1", "true", "yes", "evet", "on"}


@dataclass
class Config:
    # Instagram (Instagram API with Instagram Login)
    ig_access_token: str = field(default_factory=lambda: _env("IG_ACCESS_TOKEN"))
    ig_api_version: str = field(default_factory=lambda: _env("IG_API_VERSION", "v21.0"))
    ig_media_limit: int = field(default_factory=lambda: int(_env("IG_MEDIA_LIMIT", "15")))
    ig_check_comments: bool = field(default_factory=lambda: _flag("IG_CHECK_COMMENTS", True))
    ig_check_dms: bool = field(default_factory=lambda: _flag("IG_CHECK_DMS", True))
    ig_hide_email_comments: bool = field(default_factory=lambda: _flag("IG_HIDE_EMAIL_COMMENTS", False))
    ig_comment_reply: str = field(default_factory=lambda: _env("IG_COMMENT_REPLY"))
    ig_dm_reply: str = field(default_factory=lambda: _env("IG_DM_REPLY"))

    # Google Play
    app_name: str = field(default_factory=lambda: _env("APP_NAME", "Ezan Zamanı"))
    play_package_name: str = field(default_factory=lambda: _env("PLAY_PACKAGE_NAME"))
    play_optin_url: str = field(default_factory=lambda: _env("PLAY_OPTIN_URL"))

    # Google Grubu: "join_link" (herkes katılabilir grup, linki mailde) veya
    # "directory" (Google Workspace Admin SDK ile otomatik üye ekleme)
    group_mode: str = field(default_factory=lambda: _env("GROUP_MODE", "join_link").lower())
    google_group_email: str = field(default_factory=lambda: _env("GOOGLE_GROUP_EMAIL"))
    google_group_join_url: str = field(default_factory=lambda: _env("GOOGLE_GROUP_JOIN_URL"))
    google_admin_email: str = field(default_factory=lambda: _env("GOOGLE_ADMIN_EMAIL"))
    google_service_account_json: str = field(default_factory=lambda: _env("GOOGLE_SERVICE_ACCOUNT_JSON"))

    # Kayıt (hangi mailler işlendi): "sheet" veya "json"
    state_backend: str = field(default_factory=lambda: _env("STATE_BACKEND", "json").lower())
    sheet_id: str = field(default_factory=lambda: _env("SHEET_ID"))
    sheet_tab: str = field(default_factory=lambda: _env("SHEET_TAB", "Testers"))
    state_file: str = field(default_factory=lambda: _env("STATE_FILE", "tester_state.json"))

    # Mail (Gmail SMTP + uygulama şifresi)
    smtp_host: str = field(default_factory=lambda: _env("SMTP_HOST", "smtp.gmail.com"))
    smtp_port: int = field(default_factory=lambda: int(_env("SMTP_PORT", "465")))
    smtp_user: str = field(default_factory=lambda: _env("SMTP_USER"))
    smtp_password: str = field(default_factory=lambda: _env("SMTP_PASSWORD"))
    mail_from_name: str = field(default_factory=lambda: _env("MAIL_FROM_NAME", "Ezan Zamanı"))
    mail_subject: str = field(default_factory=lambda: _env("MAIL_SUBJECT", "{app_name} test grubuna eklendin 🎉"))
    mail_template: str = field(default_factory=lambda: _env("MAIL_TEMPLATE"))

    # Genel
    ignore_emails: set[str] = field(
        default_factory=lambda: {e.strip().lower() for e in _env("IGNORE_EMAILS").split(",") if e.strip()}
    )
    max_new_per_run: int = field(default_factory=lambda: int(_env("MAX_NEW_PER_RUN", "50")))
    dry_run: bool = field(default_factory=lambda: _flag("DRY_RUN", False))

    @property
    def optin_url(self) -> str:
        if self.play_optin_url:
            return self.play_optin_url
        if self.play_package_name:
            return f"https://play.google.com/apps/testing/{self.play_package_name}"
        return ""

    @property
    def store_url(self) -> str:
        if self.play_package_name:
            return f"https://play.google.com/store/apps/details?id={self.play_package_name}"
        return ""

    def validate(self) -> list[str]:
        errors = []
        if not self.ig_access_token:
            errors.append("IG_ACCESS_TOKEN eksik")
        if not self.optin_url:
            errors.append("PLAY_PACKAGE_NAME veya PLAY_OPTIN_URL eksik")
        if self.group_mode not in {"join_link", "directory"}:
            errors.append("GROUP_MODE 'join_link' veya 'directory' olmalı")
        if self.group_mode == "join_link" and not self.google_group_join_url:
            errors.append("GROUP_MODE=join_link için GOOGLE_GROUP_JOIN_URL gerekli")
        if self.group_mode == "directory":
            for name in ("google_group_email", "google_admin_email", "google_service_account_json"):
                if not getattr(self, name):
                    errors.append(f"GROUP_MODE=directory için {name.upper()} gerekli")
        if self.state_backend not in {"sheet", "json"}:
            errors.append("STATE_BACKEND 'sheet' veya 'json' olmalı")
        if self.state_backend == "sheet" and not (self.sheet_id and self.google_service_account_json):
            errors.append("STATE_BACKEND=sheet için SHEET_ID ve GOOGLE_SERVICE_ACCOUNT_JSON gerekli")
        if not self.dry_run and not (self.smtp_user and self.smtp_password):
            errors.append("SMTP_USER ve SMTP_PASSWORD eksik")
        return errors
