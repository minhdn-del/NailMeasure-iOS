"""Start one Simulator run, reusing equivalent work and bounding the ARM queue."""
import argparse
import json
import re
import subprocess
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FLOW = "simulator.yml"
ARM, INTEL = "macos-26", "macos-26-intel"
SUITES = ("full", "smoke", "photo", "scan", "studio", "ruler", "optics")


def call(*args):
    return subprocess.check_output(args, cwd=ROOT, text=True, encoding="utf-8").strip()


def remote_head(branch):
    value = call("git", "ls-remote", "--exit-code", "origin", f"refs/heads/{branch}")
    return value.split()[0]


def same_inputs(previous, sha):
    if previous == sha:
        return True
    # Only reuse a local ancestor. Unknown commits (including shallow clones)
    # or any changed build input require a fresh run.
    try:
        call("git", "merge-base", "--is-ancestor", previous, sha)
        return not call("git", "diff", "--name-only", previous, sha, "--", ".",
                        ":(exclude)docs/**", ":(exclude)README.md", ":(exclude)CHANGELOG.md",
                        ":(exclude)AGENTS.md", ":(exclude)Tools/simulator_ci.py",
                        ":(exclude)Tests/test_simulator_ci.py")
    except subprocess.CalledProcessError:
        return False


def reuse(runs, suite, sha):
    # Newest first. A failed check must not be hidden by an older success.
    for run in runs:
        if run["event"] not in ("workflow_dispatch", "push"):
            continue
        if run["displayTitle"] not in ("Simulator - full", f"Simulator - {suite}"):
            continue
        if not same_inputs(run["headSha"], sha):
            continue
        if run["status"] != "completed" or run["conclusion"] == "success":
            return run
        return None
    return None


def launch(branch, sha, suite, host):
    if remote_head(branch) != sha:
        raise SystemExit("The remote branch changed. Check the revision before dispatch.")
    url = call("gh", "workflow", "run", FLOW, "--ref", branch,
               "-f", f"suite={suite}", "-f", f"runner={host}")
    print(host, url, flush=True)
    run = re.search(r"/actions/runs/(\d+)$", url)
    if not run:
        raise SystemExit("No run ID returned. Check GitHub Actions before dispatching again.")
    return run.group(1)


def details(run, sha):
    data = json.loads(call("gh", "run", "view", run, "--json",
                           "status,conclusion,headSha,jobs,attempt"))
    if data["headSha"] != sha or data["attempt"] != 1:
        raise SystemExit("Revision or attempt changed. Leaving this run untouched.")
    return data


def waiting(state):
    return (state["status"] == "queued" and len(state["jobs"]) == 1
            and state["jobs"][0]["status"] == "queued" and not state["jobs"][0].get("steps"))


def start(branch, sha, suite, queue_seconds):
    if remote_head(branch) != sha:
        raise SystemExit("The remote branch differs from HEAD. Check the revision first.")
    runs = json.loads(call("gh", "run", "list", "--workflow", FLOW, "--limit", "30",
                           "--branch", branch, "--json", "displayTitle,status,conclusion,url,headSha,event"))
    existing = reuse(runs, suite, sha)
    if existing:
        print("Reusing", existing["displayTitle"], existing["headSha"][:10],
              existing["conclusion"] or existing["status"], existing["url"])
        return
    run = launch(branch, sha, suite, ARM)
    deadline = time.monotonic() + queue_seconds
    while True:
        time.sleep(8)
        state = details(run, sha)
        if state["status"] != "queued":
            if state["status"] == "completed" and state["conclusion"] != "success":
                raise SystemExit("Run finished without success. Inspect the job before retrying.")
            return
        if time.monotonic() >= deadline:
            break
    # Only cancel an unassigned job that this invocation dispatched.
    if not waiting(state) or not waiting(details(run, sha)):
        return
    call("gh", "run", "cancel", run)
    for _ in range(15):
        time.sleep(4)
        final = details(run, sha)
        if final["status"] == "completed":
            if final["conclusion"] == "cancelled" and not any(j.get("steps") for j in final["jobs"]):
                launch(branch, sha, suite, INTEL)
                return
            raise SystemExit("The original run started or finished. No second dispatch.")
    raise SystemExit("Cancellation pending. No second dispatch.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("suite", choices=SUITES, default="full", nargs="?")
    parser.add_argument("--queue-seconds", type=int, default=120)
    args = parser.parse_args()
    if args.queue_seconds < 1:
        parser.error("--queue-seconds must be positive")
    if call("git", "status", "--porcelain", "--", "NailMeasure", "UITests", "Tools",
            "project.yml", "THIRD_PARTY.md", ".github/workflows/simulator.yml"):
        raise SystemExit("Commit local simulator inputs before running CI.")
    start(call("git", "symbolic-ref", "--short", "HEAD"), call("git", "rev-parse", "HEAD"),
          args.suite, args.queue_seconds)
