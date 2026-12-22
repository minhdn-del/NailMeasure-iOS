"""Summarize blind A/B trials locally. Duplicate exports must not inflate counts."""
import argparse
import csv
from collections import defaultdict
from decimal import Decimal
from pathlib import Path
from statistics import median

FINGERS = ("0", "1", "4")
KEYS = ("mode", "device", "points", "pixels", "pt_per_mm", "manual", "rules", "ppi_revision")


def summarize(files):
    groups = defaultdict(list)
    seen = set()
    for path in files:
        with path.open(encoding="utf-8-sig", newline="") as f:
            rows = list(csv.DictReader(f))
        if not rows or len({r["session"] for r in rows}) != 1:
            raise ValueError(f"{path.name} cần chứa đúng một phiên thử")
        first = rows[0]
        if first["session"] in seen:
            raise ValueError(f"{path.name} trùng phiên đã đọc")
        seen.add(first["session"])
        key = tuple(first[k] for k in KEYS)
        if first["mode"] not in ("trialA", "trialB") or first["device"] == "Simulator":
            raise ValueError(f"{path.name} không phải lượt thử lặp A/B trên máy thật")
        if len(rows) != 9 or any(tuple(r[k] for k in KEYS) != key for r in rows):
            raise ValueError(f"{path.name} không đủ 9 lượt cùng cấu hình")
        for i, row in enumerate(rows):
            if (row["slot"] != str(i+1) or row["hand"] != "left" or row["latest"] != "true"
                    or row["finger"] != FINGERS[i//3]):
                raise ValueError(f"{path.name} không đúng thứ tự thử")
        for index in range(0, 9, 3):
            block = rows[index:index+3]
            readings = [Decimal(r["screen_mm"]) for r in block if r["screen_mm"]]
            times = [Decimal(r["seconds"]) for r in block]
            if any(not t.is_finite() or t < 0 for t in times) or any(
                    not v.is_finite() or not 5 <= v <= 22 for v in readings):
                raise ValueError(f"{path.name} chứa số liệu ngoài dải")
            spread = max(readings)-min(readings) if len(readings) == 3 else None
            groups[key].append((spread, sum(times), 3-len(readings)))
    return groups


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    args = parser.parse_args()
    groups = summarize(sorted(args.directory.glob("*.csv")))
    if not groups:
        raise SystemExit("Không thấy CSV thử lặp")
    for key, trials in sorted(groups.items()):
        passed = sum(d is not None and d <= Decimal("0.5") for d, _, _ in trials)
        print(dict(zip(KEYS, key)))
        print(f"Đủ ba lượt và dao động ≤ 0,5 mm: {passed}/{len(trials)} nhóm")
        print("Số lượt bỏ qua", sum(n for _, _, n in trials))
        print("Trung vị giây cho ba lần căn", median(t for _, t, _ in trials))
    print("Đây là độ lặp lại. Kiểm tra số người độc lập và số đo đối chứng riêng.")
