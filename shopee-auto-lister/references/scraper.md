# pdd_scraper.py Reference

## Responsibility
Connect to Bit Browser via CDP, open each PDD_SHOP_URLS store, scroll-load all product cards,
visit each detail page, extract data, save to products.json.

## Output Schema (products.json)
```json
[
  {
    "goods_id": "123456789",
    "url": "https://mobile.yangkeduo.com/goods.html?goods_id=123456789",
    "title_cn": "适用于iPhone15手机壳透明防摔",
    "price_cny": 9.9,
    "cover_image": "https://img.pddpic.com/...",
    "images": ["https://...", "https://..."],
    "specs": ["iPhone15", "iPhone14", "黑色", "透明"],
    "desc_cn": "商品描述...",
    "sales_text": "月销1000+"
  }
]
```

## CDP Connection Pattern
```python
browser = playwright.chromium.connect_over_cdp(f"http://localhost:{BIT_BROWSER_PORT}")
context = browser.contexts[0]
page = context.pages[0]
```

## Scroll Loading Strategy
```python
while scroll_count < MAX_SCROLLS:
    prev_height = page.evaluate("document.body.scrollHeight")
    page.evaluate("window.scrollTo(0, document.body.scrollHeight)")
    time.sleep(random.uniform(SCROLL_PAUSE_MIN, SCROLL_PAUSE_MAX))
    new_height = page.evaluate("document.body.scrollHeight")
    if new_height == prev_height:
        break  # reached bottom
    scroll_count += 1
```

## Deduplication
- Maintain `scraped_urls.txt` — one URL per line
- On startup, load into a set; skip any URL already in set
- Append new URLs immediately after successful scrape

## Image URL Cleanup
Strip CDN transform params to get original resolution:
```python
import re
clean_url = re.sub(r'\?.*$', '', img_src)  # remove all query params
# or keep only the base path before any size suffix
```

## CAPTCHA Handling
PDD occasionally shows slider/image CAPTCHA. Detect and pause:
```python
if page.query_selector('[class*="captcha"], [class*="verify"]'):
    print("[!] CAPTCHA detected — please solve in Bit Browser window, then press Enter")
    input()
```

## Selector Strategy
PDD selectors vary by page version. Try in order, use first match:
```python
CARD_SELECTORS = [
    '[class*="goods-item"]',
    '[class*="product-item"]',
    '[class*="item-wrap"]',
    '._3BSNS',
]
```
