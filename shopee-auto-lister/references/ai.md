# ai_processor.py Reference

## Responsibility
Call DeepSeek API to transform Chinese product data into Shopee Malaysia listings.
Input: products.json. Output: processed.json.

## DeepSeek Client Setup
DeepSeek is OpenAI-compatible:
```python
from openai import OpenAI
from config import DEEPSEEK_API_KEY, DEEPSEEK_BASE_URL, DEEPSEEK_MODEL

client = OpenAI(api_key=DEEPSEEK_API_KEY, base_url=DEEPSEEK_BASE_URL)
```

## System Prompt
```
You are a Shopee Malaysia product listing specialist for phone cases.
Your job is to convert Chinese product data into optimized English listings.
Always return ONLY valid JSON. No markdown. No preamble. No explanation.
```

## User Prompt Template
```python
PROMPT = """
Convert this Chinese phone case product into a Shopee Malaysia listing.

Input:
- Chinese title: {title_cn}
- Specs/variants: {specs}
- Chinese description: {desc_cn}
- Pinduoduo price: {price_cny} CNY
- Price multiplier: {multiplier}x → target MYR {price_myr}

Return this exact JSON structure:
{{
  "title_en": "60 chars max, include phone model + 2-3 keywords",
  "description": "150-200 words English, include: phone case, protective cover, shockproof, slim fit, precise cutouts",
  "specs_mapped": [
    {{"name": "Compatible Model", "values": ["iPhone 15", "iPhone 14"]}},
    {{"name": "Color", "values": ["Clear", "Black", "Pink"]}}
  ],
  "price_myr": {price_myr},
  "tags": ["phone case", "iphone case", "protective cover"]
}}
"""
```

## Output Schema (processed.json)
```json
[
  {
    "goods_id": "123456789",
    "title_en": "iPhone 15 Case Clear Shockproof Slim Protective Cover",
    "description": "Premium phone case designed for iPhone 15...",
    "specs_mapped": [
      {"name": "Compatible Model", "values": ["iPhone 15", "iPhone 14", "iPhone 13"]},
      {"name": "Color", "values": ["Clear", "Black", "Pink"]}
    ],
    "price_myr": 27.90,
    "tags": ["phone case", "iphone case", "protective cover"],
    "images_local": ["./images/123456789/1.jpg", "./images/123456789/2.jpg"],
    "source_url": "https://mobile.yangkeduo.com/goods.html?goods_id=123456789"
  }
]
```

## Pricing Logic
```python
import math
from config import PRICE_MULTIPLIER, PRICE_MIN_MYR, PRICE_TAIL

def calc_myr_price(cny: float) -> float:
    raw = max(cny * PRICE_MULTIPLIER, PRICE_MIN_MYR)
    floored = math.floor(raw)
    candidate = floored + PRICE_TAIL
    return candidate if candidate >= raw else candidate + 1.0
```

## Error Handling
```python
import json, re

def parse_deepseek_response(text: str) -> dict:
    # Strip markdown fences if present
    text = re.sub(r'```json|```', '', text).strip()
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        # Try to extract JSON object
        match = re.search(r'\{.*\}', text, re.DOTALL)
        if match:
            return json.loads(match.group())
        raise ValueError(f"Cannot parse JSON from: {text[:200]}")
```

## Rate Limiting
- Add `time.sleep(0.5)` between API calls to avoid hitting rate limits
- On failure, retry up to 3 times with exponential backoff
- If still failing after 3 retries, skip product and log to failed.json
