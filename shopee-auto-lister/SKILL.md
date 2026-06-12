---
name: shopee-auto-lister
description: >
  Full automated Shopee Malaysia product listing workflow. Use this skill whenever the user wants to:
  scrape products from Pinduoduo (拼多多) competitor stores, process product images, generate localized
  English/Bahasa Malaysia listings via DeepSeek API, or auto-upload products to Shopee seller backend
  via Playwright + Bit Browser CDP connection. Triggers on any mention of: Shopee automation, auto
  listing, 自动上品, Shopee上架, PDD scraper, 拼多多爬虫, dropshipping workflow, or cross-border
  e-commerce automation. Also trigger when user wants to build, debug, extend, or run any part of
  this pipeline — even if they only mention one module.
compatibility:
  platform: Windows
  tools: [Python 3.10+, Playwright, Bit Browser, DeepSeek API]
  dependencies: playwright, Pillow, requests, openai, schedule, rembg
---

# Shopee Auto Lister Skill

Fully automated pipeline to source phone case products from Pinduoduo competitor stores and list
them on Shopee Malaysia — zero manual intervention after setup.

## Pipeline Overview

```
拼多多 competitor store
  ↓  [pdd_scraper.py]      Playwright → Bit Browser CDP → products.json
  ↓  [image_processor.py]  Download + strip watermark + compress → ./images/
  ↓  [ai_processor.py]     DeepSeek API → EN/BM title + description + MYR price → processed.json
  ↓  [shopee_uploader.py]  Playwright → Bit Browser CDP → Shopee seller backend → uploaded.json
  ↓  [scheduler.py]        Windows Task Scheduler → runs daily at 10:00 MYT
```

## Project File Structure

```
shopee-auto-lister/
├── config.py
├── pdd_scraper.py
├── image_processor.py
├── ai_processor.py
├── shopee_uploader.py
├── scheduler.py
├── products.json
├── processed.json
├── uploaded.json
├── failed.json
└── images/{goods_id}/1.jpg ... 9.jpg
```

## Key Design Decisions

- **Bit Browser CDP** — never open a new Chrome instance; always connect via
  `playwright.chromium.connect_over_cdp(f"http://localhost:{port}")` to reuse existing
  proxy/fingerprint and minimise account ban risk
- **Random delays** — scraper: 2–5s between detail pages; uploader: 15–30s between listings
- **Daily cap** — max 20 listings/day during store warm-up period
- **Stock always 999** — dropshipping model
- **Pricing formula** — `MYR price = CNY cost × 2.8`, rounded to x.90

## Module Reference

Read the relevant reference file before writing or debugging any module:

| Module | Reference file | When to read |
|--------|---------------|--------------|
| `pdd_scraper.py` | `references/scraper.md` | Building or fixing the PDD scraper |
| `image_processor.py` | `references/image.md` | Image download, watermark removal, compression |
| `ai_processor.py` | `references/ai.md` | DeepSeek prompt, pricing logic, output schema |
| `shopee_uploader.py` | `references/uploader.md` | Shopee backend selectors, upload flow |
| `scheduler.py` | `references/scheduler.md` | Orchestration, Windows Task Scheduler |
| `config.py` | `references/config.md` | All configurable parameters |

## Quick Start for Agent

1. Read `references/config.md` first
2. Build in order: config → scraper → image → ai → uploader → scheduler
3. Verify each module's output file before proceeding to next
4. Never remove random delay logic — it is risk control, not optional
5. When Shopee selectors break, inspect live page via Bit Browser and update `references/uploader.md`

## Common Issues

| Symptom | Likely cause | Fix |
|---------|-------------|-----|
| CDP connection refused | Bit Browser window not open or wrong port | Open window, enable remote debug, check port |
| Scraper stalls mid-run | PDD CAPTCHA triggered | Manually solve in Bit Browser, script resumes |
| Images rejected by Shopee | File >2MB or not JPG | Check image_processor compression settings |
| Uploader can't find element | Shopee backend updated | Re-inspect in browser, update references/uploader.md |
| DeepSeek returns non-JSON | Prompt not strict enough | Add strict JSON instruction to system prompt |
