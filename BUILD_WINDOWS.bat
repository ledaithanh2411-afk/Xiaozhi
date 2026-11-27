@echo off
where idf.py >nul 2>nul
if errorlevel 1 (
  echo Khong tim thay idf.py. Hay mo ESP-IDF PowerShell/Command Prompt va source moi truong ESP-IDF >= 6.0.1.
  exit /b 2
)
python scripts\build.py custom/xiaozhi-s3-n16r8-tft24 --name xiaozhi-s3-n16r8-tft24 --language vi-VN
if errorlevel 1 exit /b %errorlevel%
echo Build hoan tat. Kiem tra thu muc build va log ESP-IDF truoc khi flash.
