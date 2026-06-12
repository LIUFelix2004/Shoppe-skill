# image_processor.py Reference

## Responsibility
Download images from products.json, remove watermarks, compress, convert to JPG.
Save to ./images/{goods_id}/1.jpg ... 9.jpg

## Shopee Image Requirements
- Format: JPG or PNG
- Max size: 2MB per image
- Min dimensions: 500×500px
- Max images per listing: 9
- Main image (1.jpg): white or light background preferred

## Download
```python
import requests, random

HEADERS = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
    "Referer": "https://mobile.yangkeduo.com/",
}

def download_image(url: str, path: str) -> bool:
    try:
        r = requests.get(url, headers=HEADERS, timeout=10)
        r.raise_for_status()
        with open(path, 'wb') as f:
            f.write(r.content)
        return True
    except Exception as e:
        print(f"[!] Download failed: {e}")
        return False
```

## Watermark Removal
PDD watermarks are typically in bottom-right corner (~15% of image height/width).
Cover with white rectangle:
```python
from PIL import Image, ImageDraw

def remove_watermark(img: Image.Image) -> Image.Image:
    w, h = img.size
    draw = ImageDraw.Draw(img)
    # Cover bottom-right 20% × 10% area
    draw.rectangle([(w * 0.75, h * 0.88), (w, h)], fill=(255, 255, 255))
    return img
```

Additional trick — PDD CDN supports stripping EXIF/watermark via URL param:
`url + "?imageMogr2/strip"` — try this before pixel-level removal.

## Compress to 2MB
```python
def compress_image(img: Image.Image, max_kb: int = 2000) -> Image.Image:
    # Convert to RGB first (handles RGBA/P modes)
    img = img.convert("RGB")
    # Resize if too large
    if max(img.size) > 2000:
        img.thumbnail((2000, 2000), Image.LANCZOS)
    return img

def save_compressed(img: Image.Image, path: str, max_kb: int = 2000):
    quality = 90
    while quality > 30:
        img.save(path, "JPEG", quality=quality, optimize=True)
        if os.path.getsize(path) <= max_kb * 1024:
            break
        quality -= 10
```

## Optional: Auto White Background (rembg)
For main image only — remove background and replace with white:
```python
from rembg import remove

def white_background(img: Image.Image) -> Image.Image:
    output = remove(img)  # returns RGBA
    background = Image.new("RGBA", output.size, (255, 255, 255, 255))
    background.paste(output, mask=output.split()[3])
    return background.convert("RGB")
```
Note: rembg is slow (~2s/image on CPU). Only apply to 1.jpg (main image).

## Skip Conditions
- Image download fails → skip that image, continue with others
- After processing, fewer than 1 valid image → skip entire product, log to failed.json
- Dimension < 500px after processing → skip that image
