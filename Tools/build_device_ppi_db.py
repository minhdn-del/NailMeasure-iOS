"""Rebuild the iPhone subset from the pinned DevicePpi table (MIT)."""
import argparse
import hashlib
import json
from pathlib import Path
import re
from urllib.request import urlopen

COMMIT = "9dd18102131caadde54fe198727f8295be907a17"
SOURCE = f"https://raw.githubusercontent.com/Clafou/DevicePpi/{COMMIT}/Sources/DevicePpi/Ppi.swift"
CHECKSUM = "2d4b544deeba143b0add3074fc699126c92889b210d6a52f357fd28eb44f4f29"
OUT = Path(__file__).resolve().parents[1] / "NailMeasure" / "device_ppi_db.json"


def generate(data):
    if hashlib.sha256(data).hexdigest() != CHECKSUM:
        raise ValueError("Unexpected DevicePpi revision")
    table = data.decode().split("private static var machineNamesToPpi:", 1)[1]
    models = {}
    for group, ppi in re.findall(r"\(\s*\[([^\]]+)\],\s*(\d+)\s*\)", table):
        for key in re.findall(r'"(iPhone\d+,\d+)"', group):
            if int(key[6:].split(",")[0]) >= 10:
                if key in models:
                    raise ValueError(key)
                models[key] = int(ppi)
    # https://ipsw.me/iPhone18%2C5/info/ and https://support.apple.com/en-gb/126470
    models["iPhone18,5"] = 460
    if len(models) < 35 or models.get("iPhone14,4") != 476 or models.get("iPhone14,3") != 458:
        raise ValueError("Incomplete PPI table")
    return json.dumps({"revision": COMMIT + "+17e", "models": models}, indent=2, sort_keys=True) + "\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    result = generate(args.source.read_bytes() if args.source else urlopen(SOURCE, timeout=20).read())
    if args.check:
        if OUT.read_text() != result:
            raise SystemExit("Rebuild device_ppi_db.json")
    else:
        OUT.write_bytes(result.encode())
    print(len(json.loads(result)["models"]), "iPhone identifiers")
