"""Ana akış: Instagram'ı tara -> mail bul -> test grubuna ekle -> davet maili gönder.

Çalıştırma:  python -m tester_automation.main            (normal)
             python -m tester_automation.main --dry-run  (hiçbir şey göndermeden dene)
             python -m tester_automation.main --refresh-token
"""
from __future__ import annotations

import argparse
import logging
import sys

from .config import Config
from .extract import extract_emails
from .instagram import InstagramClient, Source
from .mailer import Mailer, build_message, load_template, render
from .store import JsonStore, SheetStore, Store, now_iso

log = logging.getLogger("tester_automation")


def make_store(cfg: Config) -> Store:
    if cfg.state_backend == "sheet":
        from .google_services import sheets_api

        return SheetStore(sheets_api(cfg.google_service_account_json), cfg.sheet_id, cfg.sheet_tab)
    return JsonStore(cfg.state_file)


def collect_sources(cfg: Config, ig: InstagramClient) -> list[Source]:
    sources: list[Source] = []
    if cfg.ig_check_comments:
        try:
            sources.extend(ig.comments(cfg.ig_media_limit))
        except RuntimeError as err:
            log.error("Yorumlar okunamadı: %s", err)
    if cfg.ig_check_dms:
        try:
            sources.extend(ig.direct_messages())
        except RuntimeError as err:
            log.error("DM'ler okunamadı (instagram_business_manage_messages izni var mı?): %s", err)
    sources.sort(key=lambda s: s.timestamp)  # eskiden yeniye
    return sources


def mail_body(cfg: Config, template: str, email: str, username: str) -> tuple[str, str]:
    if cfg.group_mode == "join_link":
        group_step = f"1) Önce şu Google grubuna katıl (aynı mail hesabıyla):\n{cfg.google_group_join_url}\n"
    else:
        group_step = "1) Seni test grubuna biz ekledik, bu adımı atlayabilirsin ✅\n"
    values = {
        "username": username or "",
        "email": email,
        "app_name": cfg.app_name,
        "optin_url": cfg.optin_url,
        "store_url": cfg.store_url or cfg.optin_url,
        "group_url": cfg.google_group_join_url,
        "group_step": group_step,
    }
    subject = render(cfg.mail_subject, values)
    return subject, render(template, values)


def run(cfg: Config) -> int:
    errors = cfg.validate()
    if errors:
        for e in errors:
            log.error("Ayar hatası: %s", e)
        return 2

    ig = InstagramClient(cfg.ig_access_token, cfg.ig_api_version)
    me = ig.me
    log.info("Instagram hesabı: @%s", me.get("username"))
    own_emails = cfg.ignore_emails | ({cfg.smtp_user.lower()} if cfg.smtp_user else set())

    store = make_store(cfg)
    log.info("Kayıtlı tester sayısı: %d", len(store.emails))

    # 1) Yeni mailleri topla
    todo: list[tuple[str, Source]] = []
    queued: set[str] = set()
    for src in collect_sources(cfg, ig):
        if src.id in store.source_ids:
            continue
        emails = [e for e in extract_emails(src.text) if e not in own_emails]
        new = [e for e in emails if e not in store.emails and e not in queued]
        for e in new:
            todo.append((e, src))
            queued.add(e)
        if not new:
            store.mark_source(src.id)  # mail yok ya da zaten kayıtlı: bir daha bakma

    if not todo:
        log.info("Yeni mail yok.")
        if not cfg.dry_run:
            store.flush()
        return 0

    if len(todo) > cfg.max_new_per_run:
        log.warning("%d yeni mail var, bu turda ilk %d tanesi işlenecek.", len(todo), cfg.max_new_per_run)
        todo = todo[: cfg.max_new_per_run]

    log.info("İşlenecek yeni mail: %d", len(todo))
    if cfg.dry_run:
        for email, src in todo:
            log.info("[DRY RUN] %s  <- @%s (%s %s)", email, src.username, src.kind, src.id)
        return 0

    # 2) Gruba ekle + mail gönder
    adder = None
    if cfg.group_mode == "directory":
        from .google_services import GroupAdder

        adder = GroupAdder(cfg.google_service_account_json, cfg.google_admin_email, cfg.google_group_email)

    template = load_template(cfg.mail_template)
    failures = 0
    handled_sources: set[str] = set()
    with Mailer(cfg.smtp_host, cfg.smtp_port, cfg.smtp_user, cfg.smtp_password) as mailer:
        for email, src in todo:
            status = []
            try:
                if adder:
                    status.append(adder.add(email))
                subject, body = mail_body(cfg, template, email, src.username)
                mailer.send(build_message(cfg.smtp_user, cfg.mail_from_name, email, subject, body))
                status.append("mail_gonderildi")
            except Exception as err:  # bir kişide hata olursa diğerlerine devam et
                failures += 1
                log.error("%s işlenemedi: %s", email, err)
                continue  # kaydetme -> sonraki turda yeniden denenir

            store.record({"tarih": now_iso(), "email": email, "kaynak": src.kind,
                          "kullanici": src.username, "kaynak_id": src.id, "durum": ",".join(status)})
            log.info("✓ %s (@%s, %s) -> %s", email, src.username, src.kind, ",".join(status))

            if src.id not in handled_sources:
                handled_sources.add(src.id)
                _after_instagram(cfg, ig, src)

    store.flush()
    log.info("Bitti. Başarılı: %d, hatalı: %d", len(todo) - failures, failures)
    return 1 if failures else 0


def _after_instagram(cfg: Config, ig: InstagramClient, src: Source) -> None:
    """İsteğe bağlı: yorumu gizle / yanıtla, DM'e cevap ver. Hatalar akışı durdurmaz."""
    try:
        if src.kind == "comment":
            if cfg.ig_comment_reply:
                ig.reply_comment(src.id, cfg.ig_comment_reply.replace("{username}", src.username))
            if cfg.ig_hide_email_comments:
                ig.hide_comment(src.id)
        elif src.kind == "dm" and cfg.ig_dm_reply and src.sender_id:
            ig.send_dm(src.sender_id, cfg.ig_dm_reply.replace("{username}", src.username))
    except RuntimeError as err:
        log.warning("Instagram işlemi yapılamadı (%s %s): %s", src.kind, src.id, err)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--dry-run", action="store_true", help="Hiçbir şey ekleme/gönderme, sadece göster")
    parser.add_argument("--refresh-token", action="store_true", help="Instagram token'ını 60 gün uzat ve yazdır")
    args = parser.parse_args(argv)
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")

    cfg = Config()
    if args.dry_run:
        cfg.dry_run = True
    if args.refresh_token:
        data = InstagramClient(cfg.ig_access_token, cfg.ig_api_version).refresh_token()
        print(f"Yeni token ({int(data.get('expires_in', 0)) // 86400} gün geçerli):\n{data['access_token']}")
        return 0
    return run(cfg)


if __name__ == "__main__":
    sys.exit(main())
