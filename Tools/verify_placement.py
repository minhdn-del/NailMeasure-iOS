"""Check the original Simulator PNG files against the virtual 460 ppi screen.

Run with Python and Pillow after downloading the simulator artifact.
This measures rendered pixels. A physical display needs its own ruler check.
"""
import sys
from pathlib import Path
from statistics import median
from PIL import Image


def mint(rgb):
    r, g, b = rgb
    return g > 115 and g - r > 54 and b - r > 32


def check(folder, name, mm, horizontal=False):
    with Image.open(folder / f"sizer-{name}.png") as source:
        image = source.convert("RGB")
    w, h = image.size
    calibration = name == "calibration"
    expected = 6 if calibration else 2
    if horizontal:
        positions = range(int(0.08*w), int(0.92*w), 7)
        scan = range(int(0.55*h), int(0.94*h))
    else:
        positions = range(int(0.15*h), int(0.53*h), 5) if calibration else range(int(0.59*h), int(0.91*h), 5)
        scan = range(int(0.07*w), int(0.93*w))
    samples = []
    pixels = image.load()
    for a in positions:
        groups = []
        for b in scan:
            if mint(pixels[a, b] if horizontal else pixels[b, a]):
                if not groups or groups[-1][-1] != b - 1:
                    groups.append([])
                groups[-1].append(b)
        if len(groups) == expected and all(len(g) < 9 for g in groups):
            samples.append([sum(g) / len(g) for g in groups])
    if len(samples) < 25:
        raise ValueError(f"{name} does not show enough clear guide lines")
    centers = [median(group) for group in zip(*samples)]
    span = centers[-1] - centers[0]
    if abs(span - mm * 460 / 25.4) >= 1.1:
        raise ValueError(f"Unexpected {name} span {span} px")
    if calibration and any(abs(b - a - 10 * 460 / 25.4) >= 1.1 for a, b in zip(centers, centers[1:])):
        raise ValueError("Calibration ticks are not spaced 10 mm apart")
    if horizontal:
        mid = round(sum(centers)/2)
        # Compare patches inside the expected nail area. A single bright glyph
        # in the AI label on the opposite side must not reverse the direction.
        def nail_red(cx):
            return median(pixels[x, y][0]
                          for x in range(cx - w//25, cx + w//25, 4)
                          for y in range(mid - round(span/6), mid + round(span/6), 4))

        left = nail_red(3*w//10)
        right = nail_red(7*w//10)
        if (left - right if name == "thumb-left" else right - left) < 20:
            raise ValueError(f"Thumb guide did not enter from {name}")
    print(f"{name} {mm} mm / {span:.2f} px / {len(samples)} samples")


if __name__ == "__main__":
    root = Path(sys.argv[1])
    check(root, "calibration", 50)
    check(root, "ruler", 11.1)  # the index finger opens here after a 14.2 mm thumb
    check(root, "thumb-left", 14, horizontal=True)
    check(root, "thumb-right", 14, horizontal=True)
