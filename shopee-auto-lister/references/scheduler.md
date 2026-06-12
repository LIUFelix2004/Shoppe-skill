# scheduler.py Reference

## Responsibility
Orchestrate the full pipeline. Run daily at 10:00 MYT via Windows Task Scheduler.

## Execution Flow
```python
import subprocess, sys, json
from datetime import datetime
from pathlib import Path

def run_module(script: str) -> bool:
    result = subprocess.run([sys.executable, script], capture_output=True, text=True)
    if result.returncode != 0:
        print(f"[✗] {script} failed:\n{result.stderr}")
        return False
    print(f"[✓] {script} completed")
    return True

def main():
    print(f"\n[{datetime.now()}] ── Daily run started ──")
    
    if not run_module("pdd_scraper.py"):
        return
    if not run_module("image_processor.py"):
        return
    if not run_module("ai_processor.py"):
        return
    run_module("shopee_uploader.py")  # continue even if some uploads fail
    
    print(f"[{datetime.now()}] ── Daily run complete ──\n")

if __name__ == "__main__":
    main()
```

## Windows Task Scheduler Setup

Run once in PowerShell (as Administrator):
```powershell
$action = New-ScheduledTaskAction `
    -Execute "python" `
    -Argument "C:\shopee-auto-lister\scheduler.py" `
    -WorkingDirectory "C:\shopee-auto-lister"

$trigger = New-ScheduledTaskTrigger -Daily -At "10:00AM"

$settings = New-ScheduledTaskSettingsSet `
    -ExecutionTimeLimit (New-TimeSpan -Hours 2) `
    -RestartCount 1 `
    -RestartInterval (New-TimeSpan -Minutes 5)

Register-ScheduledTask `
    -TaskName "ShopeeAutoLister" `
    -Action $action `
    -Trigger $trigger `
    -Settings $settings `
    -RunLevel Highest
```

Or via schtasks CLI:
```bash
schtasks /create /tn "ShopeeAutoLister" /tr "python C:\shopee-auto-lister\scheduler.py" /sc daily /st 10:00 /f
```

## Prerequisites for Scheduled Run
- Bit Browser must be running with the store window open before 10:00
- Set Bit Browser to auto-launch at Windows startup
- Use Windows auto-login if machine restarts overnight

## Log File
Redirect output for debugging:
```python
import logging
logging.basicConfig(
    filename="scheduler.log",
    level=logging.INFO,
    format="%(asctime)s %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S"
)
```
