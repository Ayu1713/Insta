#!/usr/bin/env python3
"""Full emulator QA for Reel Insights clone vs client requirements."""

from __future__ import annotations

import re
import subprocess
import sys
import time
from pathlib import Path

from PIL import Image

SERIAL = "emulator-5554"
PKG = "com.innoforgetech.reel_insights"
OUT = Path("demo_images/live_capture/qa")
PASS = []
FAIL = []
NOTES = []


def sh(*args: str, check: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(
        ["adb", "-s", SERIAL, *args],
        check=check,
        capture_output=True,
        text=True,
    )


def screencap(name: str) -> Path:
    path = OUT / name
    sh("shell", "screencap", "-p", "/sdcard/qa.png")
    sh("pull", "/sdcard/qa.png", str(path))
    return path


def brightness(path: Path) -> float:
    im = Image.open(path).convert("RGB")
    return sum(sum(c) for c in im.getdata()) / (im.size[0] * im.size[1] * 3)


def wait_brightness(name: str, *, below: float | None = None, above: float | None = None, timeout: int = 20) -> Path:
    path = OUT / name
    for i in range(timeout):
        screencap(name)
        b = brightness(path)
        print(f"  wait[{i}] {name} bright={b:.1f}")
        if below is not None and b < below:
            return path
        if above is not None and b > above:
            return path
        time.sleep(1)
    raise TimeoutError(f"brightness wait failed for {name}")


def dump_ui() -> str:
    local = OUT / "_ui.xml"
    last_err = ""
    for attempt in range(6):
        # Prefer /data/local/tmp — more reliable than /sdcard on some emulators
        remote = "/data/local/tmp/u.xml"
        sh("shell", "rm", "-f", remote, check=False)
        r = sh("shell", "uiautomator", "dump", remote, check=False)
        if r.returncode != 0:
            last_err = (r.stderr or r.stdout or "dump failed").strip()
            time.sleep(0.8)
            continue
        p = sh("pull", remote, str(local), check=False)
        if p.returncode == 0 and local.exists() and local.stat().st_size > 100:
            return local.read_text(errors="ignore")
        last_err = (p.stderr or "pull failed").strip()
        time.sleep(0.8)
    raise RuntimeError(f"uiautomator dump failed: {last_err}")


def texts(xml: str) -> list[str]:
    seen: list[str] = []
    for m in re.finditer(r'(?:text|content-desc)="([^"]+)"', xml):
        t = m.group(1).replace("&#10;", " | ").strip()
        if t and t not in seen:
            seen.append(t)
    return seen


def find_tap(xml: str, pattern: str) -> tuple[int, int] | None:
    rx = re.compile(pattern, re.I)
    for m in re.finditer(
        r'content-desc="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',
        xml,
    ):
        if rx.search(m.group(1)):
            x1, y1, x2, y2 = map(int, m.groups()[1:])
            return (x1 + x2) // 2, (y1 + y2) // 2
    for m in re.finditer(
        r'text="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',
        xml,
    ):
        if rx.search(m.group(1)):
            x1, y1, x2, y2 = map(int, m.groups()[1:])
            return (x1 + x2) // 2, (y1 + y2) // 2
    return None


def tap(xy: tuple[int, int]) -> None:
    sh("shell", "input", "tap", str(xy[0]), str(xy[1]))


def swipe(x1: int, y1: int, x2: int, y2: int, dur: int = 400) -> None:
    sh("shell", "input", "swipe", str(x1), str(y1), str(x2), str(y2), str(dur))


def long_press(x: int, y: int, ms: int = 1600) -> None:
    sh("shell", "input", "swipe", str(x), str(y), str(x), str(y), str(ms))


def check(name: str, ok: bool, detail: str = "") -> None:
    if ok:
        PASS.append(name)
        print(f"PASS  {name}" + (f" — {detail}" if detail else ""))
    else:
        FAIL.append(f"{name}: {detail}")
        print(f"FAIL  {name} — {detail}")


def require_all(label: str, found: list[str], required: list[str]) -> None:
    blob = " | ".join(found)
    missing = [r for r in required if not any(r.lower() in t.lower() for t in found)]
    check(label, not missing, f"missing={missing}" if missing else f"ok ({len(found)} nodes)")
    if missing:
        NOTES.append(f"{label} texts sample: {blob[:300]}")


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    print("SERIAL", SERIAL)

    # Launch
    sh("shell", "am", "force-stop", PKG, check=False)
    sh("shell", "am", "start", "-n", f"{PKG}/.MainActivity")
    wait_brightness("01_reel.png", below=80, timeout=25)
    xml = dump_ui()
    reel_texts = texts(xml)
    print("REEL:", reel_texts)
    require_all(
        "Reel screen content",
        reel_texts,
        [
            "Your reels",
            "mememaschine3",
            "2.5K views",
            "Open reel insights",
            "Get inspired on Edits",
            "Boost",
            "32",
            "59",
            "6",
        ],
    )
    # Side action order: likes 32, comments empty, reposts 3, shares 59, saves 6
    check("Reel likes count", "32" in reel_texts)
    check("Reel shares count", "59" in reel_texts)
    check("Reel saves count", "6" in reel_texts)

    # Open insights
    xy = find_tap(xml, r"Open reel insights|2\.5K views")
    check("Insights button found", xy is not None, str(xy))
    assert xy
    tap(xy)
    wait_brightness("02_overview.png", above=180, timeout=15)
    xml = dump_ui()
    ov = texts(xml)
    print("OVERVIEW:", ov)
    require_all(
        "Overview tab content",
        ov,
        [
            "Reel insights",
            "Overview",
            "Engagement",
            "Audience",
            "Summary",
            "2,532",
            "1,924",
            "Views over time",
            "This reel",
            "Your typical reel",
            "32",
            "0",
            "3",
            "59",
            "6",
        ],
    )

    # Engagement
    xy = find_tap(xml, r"Engagement")
    check("Engagement tab found", xy is not None, str(xy))
    assert xy
    tap(xy)
    time.sleep(1.5)
    screencap("03_engagement.png")
    xml = dump_ui()
    eg = texts(xml)
    print("ENGAGEMENT:", eg)
    require_all(
        "Engagement tab content",
        eg,
        [
            "Actions after viewing",
            "Profile visits",
            "Follows",
            "Interactions",
            "Likes",
            "Comments",
            "Reposts",
            "Shares",
            "Saves",
            "When people liked your reel",
        ],
    )
    swipe(540, 1800, 540, 900, 450)
    time.sleep(1)
    screencap("03b_engagement_likes.png")
    xml = dump_ui()
    eg2 = texts(xml)
    print("ENGAGEMENT SCROLL:", eg2)
    require_all(
        "Engagement likes chart",
        eg2,
        ["0:00", "0:17", "When people liked"],
    )

    # Audience
    xy = find_tap(dump_ui(), r"Audience")
    check("Audience tab found", xy is not None, str(xy))
    assert xy
    tap(xy)
    time.sleep(1.5)
    screencap("04_audience.png")
    xml = dump_ui()
    au = texts(xml)
    print("AUDIENCE:", au)
    require_all(
        "Audience tab content",
        au,
        [
            "Who viewed your reel",
            "Followers",
            "Non-followers",
            "42.8%",
            "57.2%",
            "Audience details",
            "Age",
            "Country",
            "Gender",
            "25-34",
            "38.6%",
        ],
    )

    # Country filter
    xy = find_tap(xml, r"^Country$")
    if xy:
        tap(xy)
        time.sleep(1)
        screencap("04b_country.png")
        ctexts = texts(dump_ui())
        print("COUNTRY:", ctexts)
        require_all("Country breakdown", ctexts, ["Germany", "78.3%", "Austria", "Switzerland"])
    else:
        check("Country filter found", False, "no Country pill")

    xy = find_tap(dump_ui(), r"^Gender$")
    if xy:
        tap(xy)
        time.sleep(1)
        screencap("04c_gender.png")
        gtexts = texts(dump_ui())
        print("GENDER:", gtexts)
        require_all("Gender breakdown", gtexts, ["Men", "Women"])
    else:
        check("Gender filter found", False, "no Gender pill")

    # Overview scroll sections
    xy = find_tap(dump_ui(), r"Overview")
    assert xy
    tap(xy)
    time.sleep(1)
    swipe(540, 1900, 540, 500, 350)
    time.sleep(1)
    screencap("05_overview_scroll1.png")
    s1 = texts(dump_ui())
    print("OV SCROLL1:", s1)
    require_all(
        "Overview impact rates",
        s1,
        ["Skip rate", "42.4%", "Share rate", "Like rate", "What impacts"],
    )
    swipe(540, 1900, 540, 500, 350)
    time.sleep(1)
    screencap("05_overview_scroll2.png")
    s2 = texts(dump_ui())
    print("OV SCROLL2:", s2)
    require_all(
        "Overview retention + sources",
        s2,
        ["How long people watched", "Top sources", "Feed", "49.9%", "Boost this reel"],
    )

    # Back to reel
    tap((63, 205))
    time.sleep(1.5)
    try:
        wait_brightness("06_reel_again.png", below=80, timeout=12)
        check("Back to reel", True)
    except TimeoutError:
        check("Back to reel", False, "still light screen")

    # Admin long-press
    long_press(540, 1200, 1700)
    time.sleep(2)
    screencap("07_admin.png")
    admin = texts(dump_ui())
    print("ADMIN:", admin)
    require_all(
        "Admin panel open",
        admin,
        ["Admin", "Save", "Username", "mememaschine3", "Likes", "Caption"],
    )

    # Scroll admin for more sections
    swipe(540, 1800, 540, 700, 400)
    time.sleep(1)
    screencap("07b_admin_scroll.png")
    admin2 = texts(dump_ui())
    print("ADMIN SCROLL:", admin2)
    require_all(
        "Admin metrics sections",
        admin2,
        ["Likes", "Comments", "Reposts", "Shares", "Saves"],
    )

    # Save and return
    xy = find_tap(dump_ui(), r"^Save$")
    check("Save button found", xy is not None, str(xy))
    if xy:
        tap(xy)
        time.sleep(2)
        screencap("08_after_save.png")
        after = texts(dump_ui())
        print("AFTER SAVE:", after)
        # Should be back on reel or insights
        check(
            "Save closes admin",
            any("Your reels" in t or "Reel insights" in t or "2.5K" in t for t in after),
            str(after[:12]),
        )

    # Unit tests
    print("\n===== flutter test =====")
    t = subprocess.run(
        ["flutter", "test"],
        cwd=str(Path.cwd()),
        capture_output=True,
        text=True,
    )
    print(t.stdout[-800:] if t.stdout else "")
    print(t.stderr[-400:] if t.stderr else "")
    check("flutter test", t.returncode == 0, f"exit={t.returncode}")

    print("\n===== ANALYZE =====")
    a = subprocess.run(
        ["flutter", "analyze", "lib"],
        cwd=str(Path.cwd()),
        capture_output=True,
        text=True,
    )
    print(a.stdout[-500:] if a.stdout else "")
    check("flutter analyze", a.returncode == 0, f"exit={a.returncode}")

    # Visual brightness sanity vs blank
    for name, expect in [
        ("01_reel.png", "dark"),
        ("02_overview.png", "light"),
        ("03_engagement.png", "light"),
        ("04_audience.png", "light"),
        ("07_admin.png", "light"),
    ]:
        p = OUT / name
        if not p.exists():
            check(f"Capture {name}", False, "missing")
            continue
        b = brightness(p)
        ok = b < 100 if expect == "dark" else b > 160
        check(f"Capture {name} ({expect})", ok, f"bright={b:.1f}")

    print("\n========== QA SUMMARY ==========")
    print(f"PASS: {len(PASS)}")
    for p in PASS:
        print(f"  ✓ {p}")
    print(f"FAIL: {len(FAIL)}")
    for f in FAIL:
        print(f"  ✗ {f}")
    for n in NOTES:
        print(f"NOTE: {n}")

    report = OUT / "QA_REPORT.txt"
    report.write_text(
        "Reel Insights QA Report\n"
        + f"PASS={len(PASS)} FAIL={len(FAIL)}\n\n"
        + "\n".join(f"PASS {p}" for p in PASS)
        + "\n"
        + "\n".join(f"FAIL {f}" for f in FAIL)
        + "\n"
    )
    print(f"Report: {report}")
    return 0 if not FAIL else 1


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as e:
        print("FATAL:", e)
        raise
