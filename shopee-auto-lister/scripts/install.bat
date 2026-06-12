@echo off
echo Installing Shopee Auto Lister dependencies...
pip install playwright Pillow requests openai schedule rembg
playwright install chromium
echo.
echo Done! Edit config.py with your settings before running.
pause
