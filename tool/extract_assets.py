from PIL import Image
from pathlib import Path

root = Path("/Volumes/Nvme_SSD/My_Projectes/InnoForgeTech-Company Projects/Flutter Projects/Instagram-Clone")
out = root / "assets" / "images"
out.mkdir(parents=True, exist_ok=True)

im = Image.open(root / "demo_images" / "IMG-20260807-WA0003.jpg").convert("RGB")
w, h = im.size
print("wa0003", w, h)
thumb = im.crop((int(w * 0.18), int(h * 0.095), int(w * 0.82), int(h * 0.40))).resize(
    (720, 720), Image.Resampling.LANCZOS
)
thumb_path = out / "thumbnail.png"
thumb.save(thumb_path)
print("thumb saved", thumb_path, thumb_path.stat().st_size)

im8 = Image.open(root / "demo_images" / "IMG-20260807-WA0008.jpg").convert("RGB")
w8, h8 = im8.size
print("wa0008", w8, h8)
# Profile avatar approx
prof = im8.crop((int(w8 * 0.035), int(h8 * 0.708), int(w8 * 0.145), int(h8 * 0.758))).resize(
    (256, 256), Image.Resampling.LANCZOS
)
prof_path = out / "profile.png"
prof.save(prof_path)
print("profile saved", prof_path, prof_path.stat().st_size)
