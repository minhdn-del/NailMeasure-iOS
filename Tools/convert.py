"""Build an offline Core ML model. Only upstream public sample masks are evaluated."""
import sys
from io import BytesIO
import hashlib
import urllib.request
import time
import numpy as np
from PIL import Image
import torch
from torch import nn
import coremltools as ct

ORIGIN = "https://huggingface.co/nngeek195/nail-segmentation-v1/resolve/c47cd209a4db2a1f8867cf0271bde627c3ddb11d/"
SHA = "69b6a986b5fa67447fc64b508012894b582a4969664a579c5890902b1a3bc198"


def fetch(path):
    for i in range(3):
        try:
            with urllib.request.urlopen(ORIGIN + path, timeout=25) as response:
                return response.read()
        except OSError:
            if i == 2:
                raise
            time.sleep(2)


def block(n, m):
    layer = nn.Module()
    layer.conv = nn.Sequential(nn.Conv2d(n, m, 3, padding=1, bias=False),
                               nn.BatchNorm2d(m), nn.ReLU(),
                               nn.Conv2d(m, m, 3, padding=1, bias=False),
                               nn.BatchNorm2d(m), nn.ReLU())
    return layer


class NailNet(nn.Module):
    def __init__(self):
        super().__init__()
        for i, channels in enumerate([32, 64, 128, 256], start=1):
            setattr(self, f"dconv_down{i}", block(3 if i == 1 else channels // 2, channels))
            if i < 4:
                setattr(self, f"up{i}", nn.ConvTranspose2d(2 * channels, channels, 2, 2))
                setattr(self, f"dconv_up{i}", block(2 * channels, channels))
        self.conv_last = nn.Conv2d(32, 1, 1)

    def forward(self, x):
        skip = []
        for i in (1, 2, 3):
            x = getattr(self, f"dconv_down{i}").conv(x)
            skip.append(x)
            x = nn.functional.max_pool2d(x, 2)
        x = self.dconv_down4.conv(x)
        for i in (3, 2, 1):
            x = getattr(self, f"up{i}")(x)
            x = getattr(self, f"dconv_up{i}").conv(torch.cat((x, skip.pop()), dim=1))
        return torch.sigmoid(self.conv_last(x))


def samples():
    base = "scripts/Model%20Train%20Stage/dataset/"
    for number in (1613, 1617, 1632, 1636, 1643, 1647, 1649, 1652, 1657):
        name = "nail_test_%06d" % number
        image = Image.open(BytesIO(fetch(base + "images/" + name + ".jpg"))).convert("RGB")
        mask = Image.open(BytesIO(fetch(base + "masks/" + name + ".png"))).convert("L")
        yield image, mask


@torch.no_grad()
def main():
    data = fetch("model/nail_segmentation_model-01.pt")
    if hashlib.sha256(data).hexdigest() != SHA:
        raise ValueError("Model checksum mismatch")
    model = NailNet()
    model.load_state_dict(torch.load(BytesIO(data), weights_only=True, map_location="cpu"))
    model.eval()
    examples = list(samples())
    scores = {}
    for size in (128, 192, 256, 384, 512):
        dice = []
        for img, mask in examples:
            rgb = np.array(img.resize((size, size)), np.float32)
            tensor = torch.from_numpy(rgb).permute(2, 0, 1).unsqueeze(0) / 127.5 - 1
            estimate = model(tensor)[0, 0].numpy() > 0.5
            ref = np.asarray(mask.resize((size, size))) > 127
            dice.append(2 * np.sum(estimate & ref) / max(1, estimate.sum() + ref.sum()))
        scores[size] = np.mean(dice)
        print("Upstream sample overlap only", size, scores[size], np.round(dice, 3))
    size = max(scores, key=scores.get)
    shape = (1, 3, size, size)
    graph = torch.jit.trace(model, torch.zeros(shape))
    converted = ct.convert(graph, convert_to="neuralnetwork",
        inputs=[ct.ImageType(name="photo", shape=shape, scale=1/127.5, bias=[-1.0]*3)],
        outputs=[ct.TensorType(name="probability")])
    converted.author = "nngeek195 / NailVirtuoso"
    converted.license = "MIT – see THIRD_PARTY.md"
    converted.short_description = "Nail region proposals. Not a metric measurement."
    converted.save("NailMask.mlmodel")
    if sys.platform != "darwin":
        print("Core ML runtime comparison requires macOS")
        return
    rgb = examples[0][0].resize((size, size))
    src = torch.from_numpy(np.array(rgb, np.float32)).permute(2, 0, 1).unsqueeze(0)
    expected = model(src/127.5-1).numpy().squeeze()
    result = converted.predict({"photo": rgb})["probability"].squeeze()
    print("Core ML size", size, "mean absolute difference", abs(expected-result).mean())
    assert expected.shape == result.shape and abs(expected-result).mean() < 0.015


if __name__ == "__main__":
    main()
