# config.py Reference

All modules import from `config.py`. Define this file first.

## Full Template

```python
# ── Bit Browser ──────────────────────────────────────────
BIT_BROWSER_PORT = 9222        # Remote debug port shown in Bit Browser UI

# ── Pinduoduo scraper ────────────────────────────────────
PDD_SHOP_URLS = [
    "https://mobile.yangkeduo.com/mall_page.html?mall_id=XXXXX",
]
MAX_SCRAPE_PER_RUN = 200
SCROLL_PAUSE_MIN = 2           # seconds
SCROLL_PAUSE_MAX = 4

# ── DeepSeek API ─────────────────────────────────────────
DEEPSEEK_API_KEY = "sk-xxxx"
DEEPSEEK_BASE_URL = "https://api.deepseek.com"
DEEPSEEK_MODEL = "deepseek-chat"

# ── Pricing ──────────────────────────────────────────────
PRICE_MULTIPLIER = 2.8         # CNY × multiplier = MYR
PRICE_MIN_MYR = 8.90
PRICE_TAIL = 0.90              # round to x.90

# ── Image processing ─────────────────────────────────────
IMAGE_MAX_KB = 2000
IMAGE_MIN_PX = 500             # minimum dimension

# ── Shopee uploader ──────────────────────────────────────
MAX_UPLOAD_PER_DAY = 20
UPLOAD_DELAY_MIN = 15          # seconds between listings
UPLOAD_DELAY_MAX = 30
SHOPEE_ADD_URL = "https://seller.shopee.com.my/portal/product/add"

# ── Paths ────────────────────────────────────────────────
PRODUCTS_JSON = "products.json"
PROCESSED_JSON = "processed.json"
UPLOADED_JSON = "uploaded.json"
FAILED_JSON = "failed.json"
IMAGES_DIR = "./images"
SCRAPED_URLS_FILE = "scraped_urls.txt"
```

## Pricing Helper

```python
import math

def calc_myr_price(cny: float) -> float:
    raw = cny * PRICE_MULTIPLIER
    raw = max(raw, PRICE_MIN_MYR)
    # round up to next x.90
    floored = math.floor(raw)
    candidate = floored + PRICE_TAIL
    return candidate if candidate >= raw else candidate + 1
```
