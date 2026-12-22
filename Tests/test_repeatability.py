import csv
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import TestCase

from Tools.repeatability import KEYS, summarize


class RepeatabilityTests(TestCase):
    def test_groups(self):
        with TemporaryDirectory() as folder:
            def export(name, mode, device="iPhone15,4"):
                path = Path(folder, name+".csv")
                with path.open("w", encoding="utf-8-sig", newline="") as f:
                    writer = csv.writer(f)
                    writer.writerow([*KEYS, "session", "hand", "finger", "latest", "slot", "screen_mm", "seconds"])
                    for index, value in enumerate([14, 14.5, 14.1, 10, 10, 10.6, 9, "", 9]):
                        writer.writerow([mode, device, 393, 1179, 6.0367, False, "pilot-1", "rev",
                                         name, "left", [0, 1, 4][index//3], "true", index+1, value, 2])
                return path

            a, b = export("a", "trialA"), export("b", "trialB")
            groups = summarize([a, b])
            self.assertEqual(len(groups), 2)
            for trials in groups.values():
                self.assertEqual(len(trials), 3)
                self.assertEqual(trials[0], (0.5, 6, 0))
                self.assertGreater(trials[1][0], 0.5)
                self.assertEqual(trials[-1], (None, 6, 1))
            for files in ([a, a], [export("sim", "trialA", "Simulator")], [export("wrong", "left")]):
                with self.assertRaises(ValueError):
                    summarize(files)
