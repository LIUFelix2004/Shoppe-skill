# shopee-auto-lister

A Claude skill for fully automated Shopee Malaysia product listing.

Scrapes phone cases from Pinduoduo competitor stores → processes images → generates EN/BM listings via DeepSeek API → auto-uploads to Shopee via Playwright + Bit Browser.

## Install

Drop the `shopee-auto-lister/` folder into your Claude skills directory, then restart Claude.

## Usage

Tell Claude:
- "帮我抓拼多多这个店铺的商品"
- "自动上架到Shopee"
- "Help me set up the auto listing pipeline"
- "Debug why the uploader is failing"

Claude will automatically use this skill to guide the task.

## Requirements
- Windows 10/11
- Python 3.10+
- Bit Browser (with remote debug enabled)
- DeepSeek API key

<!-- felix-ai-shop:start -->

---

### 🛒 Felix AI 工具小铺

各种低价 AI 工具，稳定直供 → **[felixaitools.shop/](https://felixaitools.shop/)**

<!-- felix-ai-shop:end -->
