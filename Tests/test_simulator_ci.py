"""The quick paths must never count as full release coverage."""
from pathlib import Path
from subprocess import CalledProcessError
from unittest import TestCase
from unittest.mock import patch
import re

from Tools import simulator_ci as ci


def run(suite, sha="new", conclusion="success"):
    return dict(event="workflow_dispatch", headSha=sha, displayTitle="Simulator - " + suite,
                status="completed" if conclusion else "in_progress", conclusion=conclusion)


class SimulatorPolicyTests(TestCase):
    def test_release_needs_every_check(self):
        for suite in ci.SUITES[1:]:
            self.assertIsNone(ci.reuse([run(suite)], "full", "new"))
            self.assertIsNotNone(ci.reuse([run("full")], suite, "new"))
        self.assertIsNone(ci.reuse([run("photo")], "scan", "new"))

    def test_do_not_repeat_in_progress_or_hide_new_failures(self):
        current = run("photo", conclusion="")
        self.assertIs(ci.reuse([current], "photo", "new"), current)
        self.assertIsNone(ci.reuse([run("photo", conclusion="failure"), run("full")], "photo", "new"))

    @patch.object(ci, "call")
    def test_ancestor_must_have_equivalent_inputs(self, call):
        previous = run("full", "old")
        call.side_effect = ["", "", "", "NailMeasure/Camera.swift", CalledProcessError(1, "git")]
        self.assertIs(ci.reuse([previous], "photo", "new"), previous)
        self.assertIsNone(ci.reuse([previous], "photo", "new"))
        self.assertIsNone(ci.reuse([previous], "photo", "new"))

    def test_queued_is_not_running(self):
        state = dict(status="queued", jobs=[dict(status="queued", steps=[])])
        self.assertTrue(ci.waiting(state))
        state["jobs"][0]["steps"] = [{"name": "Set up job"}]
        self.assertFalse(ci.waiting(state))

    def test_cli_matches_dispatch_and_ui_tests(self):
        workflow = (ci.ROOT / ".github/workflows/simulator.yml").read_text(encoding="utf-8")
        choices = re.search(r"suite:.*?options: \[([^\]]+)\]", workflow, re.S)
        self.assertEqual(tuple(choices[1].split(", ")), ci.SUITES)
        script = (ci.ROOT / "Tools/simulator.sh").read_text(encoding="utf-8")
        source = (ci.ROOT / "UITests/ScreenSizingTests.swift").read_text(encoding="utf-8")
        cases = re.findall(r"func (test\w+)\(", source)
        self.assertCountEqual(re.findall(r"ScreenSizingTests/(test\w+)", script), cases)
        self.assertIn("full) tests=(-only-testing:NailMeasureUITests)", script)
