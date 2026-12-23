import csv
import os
import unittest
from decimal import Decimal as D
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import TestCase
from Tools.field_validation import compare, metrics, report


class FieldTests(TestCase):
    def setUp(self):
        temp = TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.file = self.root / "P01" / "hand.csv"
        self.file.parent.mkdir()
        self.rows = [dict(session="s1", device="iPhone15,4", mode="right", rules="pilot-2",
                          slot=str(i+1), latest="true", hand="right", finger=str(i),
                          screen_mm="12", eye_mm="300", eye_source="camera", arch_ratio="0.18",
                          baseline_arc_mm="13", arc_mm="12.5", reference_arc_mm="12", error_mm="0.5")
                     for i in range(5)]

    def write(self, file=None):
        with (file or self.file).open("w", encoding="utf-8-sig", newline="") as f:
            writer = csv.DictWriter(f, fieldnames=list(self.rows[0]))
            writer.writeheader()
            writer.writerows(self.rows)

    @unittest.skipUnless(os.getenv("OPTICS_TEST_EXPORT"), "Run Tools/checks.sh with Swift")
    def test_swift_export(self):
        text = Path(os.environ["OPTICS_TEST_EXPORT"]).read_text(encoding="utf-8")
        self.file.write_text(text.replace('"test"', '"iPhone15,4"'), encoding="utf-8")
        counts, grouped = compare(self.root)
        self.assertEqual((counts["combined"], counts["missing"]), (1, 4))
        self.assertEqual(len(grouped["camera + ảnh"]), 1)
        self.assertEqual(grouped["Trỏ"][0][0], D("0.122"))

    def test_pilot(self):
        for i in range(15):
            p = self.root / f"P{i+10}"
            p.mkdir()
            for row in self.rows:
                row["session"] = str(i)
            self.write(p/"hand.csv")
        self.assertIn("đạt hai mốc số học", report(*compare(self.root)))
        self.rows[-1].update(arc_mm="11.69", error_mm="-0.31")
        self.write(p/"hand.csv")
        self.assertIn("chưa đạt", report(*compare(self.root)))

    def test_paired(self):
        self.rows[0]["screen_mm"] = ""
        self.rows[1]["reference_arc_mm"] = ""
        self.rows.append(dict(self.rows[-1], latest="false"))
        self.write()
        counts, groups = compare(self.root)
        self.assertEqual((counts["skip"],counts["missing"],counts["people"]), (1,1,1))
        self.assertEqual(groups["Tổng"], [(D(1),D("0.5"))]*3)
        self.assertIn("Chưa đủ", report(counts, groups))

    def test_pupil_source(self):
        for i, row in enumerate(self.rows):
            row["personal_pd"] = ["true", "false", "", "", "false"][i]
        self.write()
        counts, groups = compare(self.root)
        self.assertEqual(counts["personal_pd"], 1)
        self.assertEqual([len(groups[k]) for k in ["PD riêng", "PD mặc định", "PD không ghi rõ"]], [1, 2, 2])
        self.assertEqual(len(groups["camera + ảnh"]), 5)
        self.assertNotIn("Bản 14", report(counts, groups))
        self.rows[0]["eye_source"] = "fallback"
        self.write()
        with self.assertRaises(ValueError):
            compare(self.root)

    def test_thresholds(self):
        result = metrics(list(map(D, ["-0.3", "-0.3001", "0.5000", "0.5001", "0.35"])))
        self.assertEqual((result["within"],result["near"],result["short"]), (4,3,1))
        self.assertEqual(result["p90"], D("0.5001"))

    def test_invalid(self):
        for key, bad in (("device","Simulator"), ("eye_source","simulation"), ("error_mm","0.9"),
                         ("reference_arc_mm","NaN"), ("arch_ratio","0.8"), ("latest","false")):
            with self.subTest(key=key):
                saved = self.rows[0][key]
                self.rows[0][key] = bad
                self.write()
                with self.assertRaises(ValueError):
                    compare(self.root)
                self.rows[0][key] = saved

    def test_duplicates(self):
        self.write()
        second = self.file.with_name("other.csv")
        self.write(second)
        with self.assertRaises(ValueError):
            compare(self.root)
        for r in self.rows:
            r["session"] = "another"
        self.write(second)
        with self.assertRaises(ValueError):
            compare(self.root)
