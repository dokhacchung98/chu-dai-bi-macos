#!/usr/bin/env python3
"""Fetch and sanitize full Vietnamese texts for Chú Lăng Nghiêm (5 Đệ) and Kinh Địa Tạng (13 Phẩm)."""

import json
import os
import re
import struct
import sys
import unicodedata
import urllib.request

ROOT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEXTS_DIR = os.path.join(ROOT_DIR, "Texts")
FONT_PATH = os.path.join(ROOT_DIR, "Fonts", "ThuphapXuan.ttf")

LANG_NGHIEM_URL = "https://raw.githubusercontent.com/hungtvb2026/chu-lang-nghiem/main/data/verses.json"
DIA_TANG_BASE = "https://raw.githubusercontent.com/phapduyen/kinh-dia-tang/master"
DIA_TANG_FILES = [
    ("00-nghi-thuc-tri-tung.Rmd", None),
    ("01-than-thong-tren-cung-troi-dao-loi.Rmd", 1),
    ("02-phan-than-tap-hoi.Rmd", 2),
    ("03-quan-chung-sanh-nghiep-duyen.Rmd", 3),
    ("04-nghiep-cam-cua-chung-sanh.Rmd", 4),
    ("05-danh-hieu-cua-dia-nguc.Rmd", 5),
    ("06-nhu-lai-tan-than.Rmd", 6),
    ("07-loi-ich-ca-ke-con-nguoi-mat.Rmd", 7),
    ("08-cac-vua-diem-la-khen-ngoi.Rmd", 8),
    ("09-xung-danh-hieu-chu-phat.Rmd", 9),
    ("10-so-sanh-nhon-duyen-cong-duc-cua-su-bo-thi.Rmd", 10),
    ("11-dia-than-ho-phap.Rmd", 11),
    ("12-thay-nghe-duoc-loi-ich.Rmd", 12),
    ("13-dan-do-cuu-do-nhon-thien.Rmd", 13),
    ("14-pham-hoi-huong.Rmd", None),
]

DE_TITLES = {
    1: "Đệ Nhất",
    2: "Đệ Nhị",
    3: "Đệ Tam",
    4: "Đệ Tứ",
    5: "Đệ Ngũ",
}


def load_font_codepoints(ttf_path: str) -> set[int]:
    if not os.path.exists(ttf_path):
        return set()
    data = open(ttf_path, "rb").read()
    num_tables = struct.unpack(">H", data[4:6])[0]
    cmap_off = None
    for i in range(num_tables):
        tag, _, off, _ = struct.unpack(">4sIII", data[12 + i * 16 : 28 + i * 16])
        if tag == b"cmap":
            cmap_off = off
            break
    if cmap_off is None:
        return set()
    _, num_sub = struct.unpack(">HH", data[cmap_off : cmap_off + 4])
    cps = set()
    for i in range(num_sub):
        pid, _, sub_off = struct.unpack(">HHI", data[cmap_off + 4 + i * 8 : cmap_off + 12 + i * 8])
        foff = cmap_off + sub_off
        fmt = struct.unpack(">H", data[foff : foff + 2])[0]
        if fmt == 4 and (pid == 3 or pid == 0):
            _, _, seg_count_x2 = struct.unpack(">HHH", data[foff + 2 : foff + 8])
            seg_count = seg_count_x2 // 2
            pos = foff + 14
            end_code = struct.unpack(f">{seg_count}H", data[pos : pos + seg_count_x2])
            pos += seg_count_x2 + 2
            start_code = struct.unpack(f">{seg_count}H", data[pos : pos + seg_count_x2])
            pos += seg_count_x2
            id_delta = struct.unpack(f">{seg_count}h", data[pos : pos + seg_count_x2])
            pos += seg_count_x2
            id_range_pos = pos
            id_range = struct.unpack(f">{seg_count}H", data[pos : pos + seg_count_x2])
            for s in range(seg_count):
                if start_code[s] == 0xFFFF:
                    continue
                for c in range(start_code[s], end_code[s] + 1):
                    if id_range[s] == 0:
                        gid = (c + id_delta[s]) & 0xFFFF
                    else:
                        roff = id_range_pos + s * 2 + id_range[s] + (c - start_code[s]) * 2
                        gid = struct.unpack(">H", data[roff : roff + 2])[0] if roff + 2 <= len(data) else 0
                        if gid != 0:
                            gid = (gid + id_delta[s]) & 0xFFFF
                    if gid != 0:
                        cps.add(c)
    return cps


def fetch_text(url: str) -> str:
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=20) as resp:
        return resp.read().decode("utf-8")


def clean_text(text: str, allowed_cps: set[int]) -> str:
    text = unicodedata.normalize("NFC", text)
    # Fix Icelandic Eth (Ð/ð) used instead of Vietnamese Đ/đ in upstream JSON
    replacements = {
        "\u00d0": "\u0110",
        "\u00f0": "\u0111",
        "\u201c": '"',
        "\u201d": '"',
        "\u201e": '"',
        "\u00ab": '"',
        "\u00bb": '"',
        "\u2018": "'",
        "\u2019": "'",
        "\u2013": "-",
        "\u2014": "-",
        "\u2212": "-",
        "\u2026": "...",
        "\u00a0": " ",
        "\u200b": "",
        "\ufeff": "",
        "|": " - ",
    }
    for src, dst in replacements.items():
        text = text.replace(src, dst)

    # Strip RMarkdown / HTML formatting
    text = re.sub(r"\{[^{}]*\}", "", text)
    text = re.sub(r"<[^>]+>", " ", text)
    text = re.sub(r"!\[[^\]]*\]\([^\)]*\)", "", text)
    text = re.sub(r"\[([^\]]+)\]\([^\)]+\)", r"\1", text)
    text = text.replace("**", "").replace("__", "").replace("*", "").replace("`", "")
    text = re.sub(r"\s+", " ", text).strip()

    if allowed_cps:
        filtered = []
        for ch in text:
            if ch.isspace() or ord(ch) in allowed_cps:
                filtered.append(ch)
            else:
                # Replace any exotic symbol not in ThuphapXuan with space or ASCII fallback
                decomposed = unicodedata.normalize("NFKD", ch)
                ascii_fallback = "".join(c for c in decomposed if ord(c) in allowed_cps)
                if ascii_fallback:
                    filtered.append(ascii_fallback)
        text = re.sub(r"\s+", " ", "".join(filtered)).strip()
    return text


def split_into_chant_lines(paragraph: str, max_len: int = 92) -> list[str]:
    if len(paragraph) <= max_len:
        return [paragraph]
    # Split cleanly along sentence/clause endings
    sentences = re.split(r"(?<=[.!?;:])\s+", paragraph)
    out = []
    for sent in sentences:
        sent = sent.strip()
        if not sent:
            continue
        if len(sent) <= max_len:
            out.append(sent)
        else:
            # Split gently at commas if a sentence is very long
            clauses = re.split(r"(?<=,)\s+", sent)
            buf = ""
            for clause in clauses:
                if not buf:
                    buf = clause
                elif len(buf) + 1 + len(clause) <= max_len:
                    buf += " " + clause
                else:
                    out.append(buf)
                    buf = clause
            if buf:
                out.append(buf)
    return out


def build_chu_lang_nghiem(out_path: str, allowed_cps: set[int]) -> None:
    raw = fetch_text(LANG_NGHIEM_URL)
    verses = json.loads(raw)
    assert isinstance(verses, list) and len(verses) == 554, f"Expected 554 verses, got {len(verses)}"

    lines: list[tuple[str, str]] = [
        ("SYMBOL", "☸"),
        ("TITLE", "Đại Phật Đảnh"),
        ("TITLE", "Thủ Lăng Nghiêm Thần Chú"),
        ("INVOCATION", "Nam Mô Lăng Nghiêm Hội Thượng Phật Bồ Tát"),
        ("INVOCATION", "Nam Mô Lăng Nghiêm Hội Thượng Phật Bồ Tát"),
        ("INVOCATION", "Nam Mô Lăng Nghiêm Hội Thượng Phật Bồ Tát"),
    ]

    current_de = None
    for item in verses:
        de = int(item.get("de", 1))
        if de != current_de:
            current_de = de
            lines.append(("SYMBOL", "☸"))
            lines.append(("TITLE", DE_TITLES.get(de, f"Đệ {de}")))
        text = clean_text(str(item.get("text", "")), allowed_cps)
        if text:
            lines.append(("VERSE", text))

    with open(out_path, "w", encoding="utf-8") as f:
        for style, text in lines:
            f.write(f"{style}|{text}\n")
    print(f"Wrote {out_path} ({len(lines)} lines, 554 verses across 5 Đệ)")


def build_kinh_dia_tang(out_path: str, allowed_cps: set[int]) -> None:
    lines: list[tuple[str, str]] = [
        ("SYMBOL", "☸"),
        ("TITLE", "Kinh Địa Tạng Bồ Tát Bổn Nguyện"),
        ("INVOCATION", "Nam Mô Đại Nguyện Địa Tạng Vương Bồ Tát"),
        ("INVOCATION", "Nam Mô Đại Nguyện Địa Tạng Vương Bồ Tát"),
        ("INVOCATION", "Nam Mô Đại Nguyện Địa Tạng Vương Bồ Tát"),
    ]

    for fname, chapter_num in DIA_TANG_FILES:
        raw = fetch_text(f"{DIA_TANG_BASE}/{fname}")
        para_buf: list[str] = []

        def flush_para():
            nonlocal para_buf
            if not para_buf:
                return
            joined = clean_text(" ".join(para_buf), allowed_cps)
            para_buf = []
            if not joined:
                return
            for piece in split_into_chant_lines(joined):
                lines.append(("VERSE", piece))

        for raw_line in raw.splitlines():
            s = raw_line.strip()
            if not s or s.startswith("---") or s.startswith("```"):
                flush_para()
                continue
            if s.startswith("# (PART"):
                flush_para()
                part_title = clean_text(re.sub(r"^#\s*\(PART\\?\*?\)\s*", "", s), allowed_cps)
                if part_title:
                    lines.append(("SYMBOL", "☸"))
                    lines.append(("TITLE", part_title))
                continue
            if s.startswith("# "):
                flush_para()
                heading = clean_text(s[2:], allowed_cps)
                if heading:
                    lines.append(("SYMBOL", "☸"))
                    if chapter_num is not None:
                        lines.append(("TITLE", f"Phẩm {chapter_num}: {heading}"))
                    else:
                        lines.append(("TITLE", heading))
                continue
            if s.startswith("## "):
                flush_para()
                sub = clean_text(s[3:], allowed_cps)
                if sub:
                    lines.append(("INVOCATION", sub))
                continue
            if s.startswith("### "):
                flush_para()
                sub = clean_text(s[4:], allowed_cps)
                if sub:
                    lines.append(("INVOCATION", sub))
                continue
            if "<center>" in s.lower():
                flush_para()
                centered = clean_text(s, allowed_cps)
                if centered:
                    lines.append(("INVOCATION", centered))
                continue
            if s.startswith(">"):
                flush_para()
                quoted = clean_text(s.lstrip(">").strip(), allowed_cps)
                if quoted:
                    for piece in split_into_chant_lines(quoted):
                        lines.append(("VERSE", piece))
                continue

            # Preserve verse lines (trailing double spaces in Rmd indicate deliberate line break)
            if raw_line.endswith("  "):
                para_buf.append(s)
                flush_para()
            else:
                para_buf.append(s)

        flush_para()

    with open(out_path, "w", encoding="utf-8") as f:
        for style, text in lines:
            f.write(f"{style}|{text}\n")
    print(f"Wrote {out_path} ({len(lines)} lines across Nghi thức + 13 Phẩm + Hồi hướng)")


def verify_file_glyphs(path: str, allowed_cps: set[int]) -> None:
    if not allowed_cps:
        return
    missing = set()
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            parts = line.rstrip("\n").split("|", 1)
            if len(parts) != 2 or parts[0] == "SYMBOL":
                continue
            for ch in parts[1]:
                if not ch.isspace() and ord(ch) not in allowed_cps:
                    missing.add(ch)
    print(f"Glyph check {os.path.basename(path)}: missing={len(missing)} {sorted(missing)}")


def main() -> None:
    os.makedirs(TEXTS_DIR, exist_ok=True)
    force = "--force" in sys.argv
    allowed_cps = load_font_codepoints(FONT_PATH)

    ln_path = os.path.join(TEXTS_DIR, "chu_lang_nghiem.txt")
    dt_path = os.path.join(TEXTS_DIR, "kinh_dia_tang.txt")

    if force or not os.path.exists(ln_path):
        build_chu_lang_nghiem(ln_path, allowed_cps)
    if force or not os.path.exists(dt_path):
        build_kinh_dia_tang(dt_path, allowed_cps)

    verify_file_glyphs(ln_path, allowed_cps)
    verify_file_glyphs(dt_path, allowed_cps)


if __name__ == "__main__":
    main()
