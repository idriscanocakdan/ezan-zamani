from tester_automation.extract import extract_emails


def test_basic():
    assert extract_emails("mailim Ali.Veli@Gmail.com teşekkürler") == ["ali.veli@gmail.com"]


def test_obfuscated_and_typos():
    assert extract_emails("ahmet (at) gmail.com") == ["ahmet@gmail.com"]
    assert extract_emails("ayse @ gmail . com") == ["ayse@gmail.com"]
    assert extract_emails("mehmet@gmail.con") == ["mehmet@gmail.com"]


def test_multiple_and_dedupe():
    text = "a@x.com, b@y.org ve yine a@x.com."
    assert extract_emails(text) == ["a@x.com", "b@y.org"]


def test_no_email():
    assert extract_emails("@idriscanocakdan harika olmuş") == []
    assert extract_emails(None) == []
