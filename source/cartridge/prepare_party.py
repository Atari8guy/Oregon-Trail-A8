"""Convert the supplied party illustration crop to a 4-colour native bitmap."""
from pathlib import Path
from PIL import Image
import numpy as np

root = Path(__file__).parent
im = Image.open(root / 'party_reference.png').convert('RGB').resize((144, 52), Image.Resampling.BOX)
a = np.asarray(im, np.uint8)
r = a[:, :, 0].astype(int)
g = a[:, :, 1].astype(int)
b = a[:, :, 2].astype(int)
mx = a.max(2).astype(int)
mn = a.min(2).astype(int)

q = np.zeros((52, 144), np.uint8)
# black background and outlines
q[mx < 60] = 0
# warm brown details: wagon wood, hats, rifle, animal accents
q[(r > 110) & (g > 55) & (g < 180) & (b < 140) & (r >= g)] = 3
# violet / blue clothing accents
q[((b > 130) & (r > 110) & (g < 170)) | ((r > 140) & (b > 120) & (g < 130))] = 1
# white / light grey figures and canvas
q[(mx >= 170) & (mx - mn < 90)] = 2
# fallback for any remaining visible midtones
q[(q == 0) & (mx >= 85)] = 2

q0 = np.zeros((56, 160), np.uint8)
q0[2:54, 8:152] = q
packed = ((q0[:, 0::4] << 6) | (q0[:, 1::4] << 4) | (q0[:, 2::4] << 2) | q0[:, 3::4]).tobytes()
(root / 'party_art.bin').write_bytes(packed.ljust(18 * 128, b'\x00'))
