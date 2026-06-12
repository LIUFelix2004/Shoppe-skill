# shopee_uploader.py Reference

## Responsibility
Connect to Bit Browser, open Shopee seller backend, upload each product from processed.json.
Record successful uploads to uploaded.json. Record failures to failed.json.

## CDP Connection
Same pattern as scraper — always reuse existing Bit Browser window:
```python
browser = playwright.chromium.connect_over_cdp(f"http://localhost:{BIT_BROWSER_PORT}")
context = browser.contexts[0]
page = context.pages[0]
page.goto(SHOPEE_ADD_URL, wait_until="domcontentloaded")
```

## Upload Sequence
For each product in processed.json (skipping any goods_id already in uploaded.json):

1. Navigate to add product page
2. Upload images
3. Fill title
4. Select category
5. Fill description
6. Add variants (model + color)
7. Set price and stock per variant
8. Configure shipping
9. Publish
10. Capture listed product ID
11. Sleep random 15–30s

## Selector Map
These selectors are current as of mid-2024. Re-inspect if any step fails.

```python
SELECTORS = {
    # Image upload
    "img_upload_input": 'input[type="file"][accept*="image"]',
    
    # Product title
    "title_input": 'input[placeholder*="Product Name"], input[placeholder*="product name"]',
    
    # Category
    "category_btn": '[class*="category"] button, button:has-text("Select Category")',
    
    # Description
    "desc_textarea": 'textarea[placeholder*="description"], div[contenteditable][class*="description"]',
    
    # Add variant button
    "add_variant_btn": 'button:has-text("Add Variation"), button:has-text("+ Add")',
    
    # Variant name input (appears after clicking add)
    "variant_name_input": 'input[placeholder*="Variation Name"], input[placeholder*="variation"]',
    
    # Price input per SKU row
    "price_input": 'input[placeholder*="Price"]',
    
    # Stock input per SKU row  
    "stock_input": 'input[placeholder*="Stock"]',
    
    # Publish button
    "publish_btn": 'button:has-text("Save and Publish"), button:has-text("Publish")',
    
    # Success indicator
    "success_indicator": '[class*="success"], :has-text("Product published"), :has-text("listed successfully")',
}
```

## Image Upload
```python
def upload_images(page, image_paths: list[str]):
    page.wait_for_selector(SELECTORS["img_upload_input"])
    page.set_input_files(SELECTORS["img_upload_input"], image_paths[:9])
    # Wait for all thumbnails to appear
    page.wait_for_selector('[class*="img-thumbnail"], [class*="image-preview"]', timeout=30000)
```

## Variant Setup
Shopee Malaysia uses two variant levels (e.g. Model + Color):
```python
def add_variants(page, specs_mapped: list[dict]):
    for spec in specs_mapped[:2]:  # Shopee supports max 2 variant tiers
        page.click(SELECTORS["add_variant_btn"])
        page.fill(SELECTORS["variant_name_input"], spec["name"])
        for value in spec["values"]:
            page.press(SELECTORS["variant_name_input"], "Enter")
            page.type(SELECTORS["variant_name_input"], value)
        page.press(SELECTORS["variant_name_input"], "Enter")
```

## Price & Stock Fill
After variants are set, Shopee shows a grid of SKU rows.
Use "Apply to All" button to fill price/stock in bulk:
```python
def fill_price_stock(page, price_myr: float, stock: int = 999):
    # Try bulk fill first
    bulk_price = page.query_selector('button:has-text("Apply to All")')
    if bulk_price:
        page.fill(SELECTORS["price_input"], str(price_myr))
        page.fill(SELECTORS["stock_input"], str(stock))
        bulk_price.click()
    else:
        # Fill each row individually
        for price_el in page.query_selector_all(SELECTORS["price_input"]):
            price_el.fill(str(price_myr))
        for stock_el in page.query_selector_all(SELECTORS["stock_input"]):
            stock_el.fill(str(stock))
```

## After Publish — Capture Product ID
```python
page.wait_for_selector(SELECTORS["success_indicator"], timeout=30000)
# Product ID is usually in the URL after redirect
product_id = page.url.split("/")[-1].split("?")[0]
```

## Uploaded Record Schema
```json
[
  {
    "goods_id": "123456789",
    "shopee_item_id": "987654321",
    "title_en": "iPhone 15 Case Clear Shockproof",
    "price_myr": 27.90,
    "uploaded_at": "2024-06-12T10:23:45"
  }
]
```

## Anti-Detection Rules
- NEVER skip random delays between uploads
- Do not run uploader and scraper simultaneously in same Bit Browser window
- If Shopee shows unusual CAPTCHA or re-login prompt, pause and handle manually
