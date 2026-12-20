"""Google servis hesabı ile Admin SDK (grup üyeliği) ve Sheets erişimi."""
from __future__ import annotations

import json
import logging

log = logging.getLogger(__name__)

GROUP_SCOPE = "https://www.googleapis.com/auth/admin.directory.group.member"
SHEETS_SCOPE = "https://www.googleapis.com/auth/spreadsheets"


def _credentials(sa_json: str, scopes: list[str], subject: str | None = None):
    from google.oauth2 import service_account

    info = json.loads(sa_json)
    creds = service_account.Credentials.from_service_account_info(info, scopes=scopes)
    return creds.with_subject(subject) if subject else creds


def _build(api: str, version: str, creds):
    from googleapiclient.discovery import build

    return build(api, version, credentials=creds, cache_discovery=False)


class GroupAdder:
    """Google Workspace grubuna üye ekler (domain-wide delegation gerekir)."""

    def __init__(self, sa_json: str, admin_email: str, group_email: str):
        creds = _credentials(sa_json, [GROUP_SCOPE], subject=admin_email)
        self.api = _build("admin", "directory_v1", creds)
        self.group = group_email

    def add(self, email: str) -> str:
        from googleapiclient.errors import HttpError

        try:
            self.api.members().insert(groupKey=self.group, body={"email": email, "role": "MEMBER"}).execute()
            return "eklendi"
        except HttpError as err:
            if err.resp.status == 409:  # zaten üye
                return "zaten_uye"
            raise


def sheets_api(sa_json: str):
    return _build("sheets", "v4", _credentials(sa_json, [SHEETS_SCOPE]))
