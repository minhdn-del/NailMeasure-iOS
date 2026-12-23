"""Local paired comparison of iPhone CSV exports, one subdirectory per participant."""
import argparse
import csv
from collections import Counter, defaultdict
from decimal import Decimal as D, InvalidOperation
from pathlib import Path
from statistics import median


def number(text, low, high):
    try:
        n = D(text)
    except (TypeError, InvalidOperation):
        raise ValueError("Trường số trống hoặc sai định dạng") from None
    if not n.is_finite() or not low <= n <= high:
        raise ValueError("Giá trị ngoài phạm vi")
    return n


def compare(root):
    sessions, slots, revisions = set(), set(), set()
    people, combined, counts, paired = set(), set(), Counter(), defaultdict(list)
    modes = {"left": ["left"], "right": ["right"], "both": ["left", "right"]}
    for path in sorted(root.glob("*/*.csv")):
        with path.open(encoding="utf-8-sig", newline="") as f:
            rows = list(csv.DictReader(f))
        if not rows:
            raise ValueError("Tệp rỗng")
        first = rows[0]
        mode, sid = first["mode"], first["session"]
        if mode not in modes or not sid or sid in sessions:
            raise ValueError("Sai chế độ đo hoặc trùng phiên")
        sessions.add(sid)
        revisions.add(first["rules"])
        if len(revisions) != 1 or not first["rules"]:
            raise ValueError("Hãy tách theo phiên bản thuật toán")
        expected = [(h, str(f)) for h in modes[mode] for f in range(5)]
        latest = set()
        for r in rows:
            if (not r["device"].startswith("iPhone") or r["eye_source"] == "simulation"
                    or any(r[k] != first[k] for k in ("session","rules","device","mode"))):
                raise ValueError("Không nhận dữ liệu mô phỏng hoặc trộn phiên")
            if r["latest"] == "false":
                continue
            slot = int(r["slot"])
            if (r["latest"] != "true" or not 1 <= slot <= len(expected)
                    or expected[slot-1] != (r["hand"], r["finger"]) or slot in latest):
                raise ValueError("Sai ngón hoặc trùng dòng mới nhất")
            latest.add(slot)
            key = (path.parent.name, r["hand"], r["finger"])
            if key in slots:
                raise ValueError("Chỉ dùng một lượt chính cho mỗi ngón của từng người")
            slots.add(key)
            if not r["screen_mm"]:
                counts["skip"] += 1
                continue
            number(r["screen_mm"], 5, 22)
            number(r["eye_mm"], 200, 500)
            source = r["eye_source"]
            if source not in {"camera","manualDefault","fallback"}:
                raise ValueError("Thiếu nguồn khoảng cách mắt")
            pd = r.get("personal_pd", "")
            if pd not in {"", "true", "false"} or (pd and source != "camera"):
                raise ValueError("Nguồn PD không khớp với khoảng cách mắt")
            counts[source] += 1
            if pd == "true":
                counts["personal_pd"] += 1
            if r["arch_ratio"]:
                number(r["arch_ratio"], 0, D("0.5"))
                counts["profile"] += 1
            if not r["reference_arc_mm"]:
                counts["missing"] += 1
                continue
            ref = number(r["reference_arc_mm"], 1, 40)
            old = number(r["baseline_arc_mm"], 1, 70) - ref
            new = number(r["arc_mm"], 1, 70) - ref
            if abs(new - number(r["error_mm"], -70, 70)) > D("0.0002"):
                raise ValueError("Sai lệch không khớp số đối chứng")
            people.add(path.parent.name)
            if source == "camera" and r["arch_ratio"]:
                combined.add(path.parent.name)
            label = source + (" + ảnh" if r["arch_ratio"] else " + vòm chọn")
            finger = ("Cái", "Trỏ", "Giữa", "Áp út", "Út")[int(r["finger"])]
            if source == "camera":
                pd_label = "PD riêng" if pd == "true" else ("PD mặc định" if pd == "false" else "PD không ghi rõ")
                paired[pd_label].append((old, new))
            for group in ("Tổng", label, finger, r["device"]):
                paired[group].append((old, new))
        if len(latest) != len(expected):
            raise ValueError("Phiên thiếu dòng cuối của một hoặc nhiều ngón")
    if not sessions:
        raise ValueError("Cần mỗi người một thư mục chứa CSV từ bản 14 trở lên")
    counts.update(people=len(people), combined=len(combined), slots=len(slots), sessions=len(sessions))
    return counts, paired


def metrics(errors):
    absolute = sorted(abs(e) for e in errors)
    n = len(absolute)
    return dict(n=n, bias=sum(errors)/n, med=median(absolute), p90=absolute[(9*n-1)//10],
                near=sum(x <= D("0.35") for x in absolute), within=sum(x <= D("0.5") for x in absolute),
                short=sum(e < D("-0.3") for e in errors))


def report(counts, paired):
    lines = [f"Số người có đối chứng {counts['people']} · Số ngón trong lượt đo {counts['slots']}",
             f"Bỏ qua {counts['skip']} · Thiếu đối chứng {counts['missing']} · Có ảnh vòm {counts['profile']}",
             f"Mắt qua camera {counts['camera']} · PD riêng {counts['personal_pd']} · Dự phòng {counts['fallback']} · Mặc định {counts['manualDefault']}"]
    if not paired:
        return "\n".join(lines + ["Không có cặp đối chứng để so sánh."])
    lines += ["", "| Nhóm | Cách tính | n | Lệch TB mm | Trung vị tuyệt đối mm | P90 tuyệt đối mm | Trong 0,35 mm | Trong 0,5 mm | Hụt > 0,3 mm |",
              "|---|---|---|---|---|---|---|---|---|"]
    for group, pairs in paired.items():
        for mode, errors in zip(("Bản 13 tính lại", "Kết quả trong CSV"), zip(*pairs)):
            m = metrics(errors)
            lines.append(f"| {group} | {mode} | {m['n']} | {m['bias']:.3f} | {m['med']:.3f} | {m['p90']:.3f} | "
                         f"{m['near']/m['n']:.1%} | {m['within']/m['n']:.1%} | {m['short']} |")
    m = metrics([pair[1] for pair in paired["Tổng"]])
    lines.append(f"Số người có ít nhất một ngón dùng cả camera trước và ảnh vòm kèm đối chứng {counts['combined']}")
    combined = paired.get("camera + ảnh", [])
    if counts["combined"] < 15 or counts["missing"] or counts["skip"]:
        lines.append("Chưa đủ dữ liệu để đánh giá cả hai tính năng theo kế hoạch.")
    elif (10*m["within"] < 9*m["n"] or m["short"]
          or 10*metrics([p[1] for p in combined])["within"] < 9*len(combined)):
        lines.append("Mẫu này chưa đạt các mốc thử.")
    else:
        lines.append("Mẫu này đạt hai mốc số học. Cần xem riêng từng nhóm và kiểm tra tính độc lập của mẫu.")
    return "\n".join(lines)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", type=Path)
    try:
        print(report(*compare(parser.parse_args().root)))
    except (ValueError, KeyError, OSError, csv.Error) as exc:
        raise SystemExit(f"Không thể tổng hợp • {exc}") from None
