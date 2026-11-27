# Báo cáo gộp hai gói source

## Kết luận

Nhánh build chính lấy Xiaozhi ESP32 v2.5.2 custom S3 N16R8 làm nền. Extension được kiểm tra và giữ nguyên ở `extras/xiaozhi-esp32-ext-original-reference.zip`, nhưng không copy nguyên xi các file vào CMake build.

## Vì sao không ghép nguyên extension?

| Hạng mục | Source Xiaozhi custom | Gói extension |
|---|---|---|
| LCD | ILI9341 | ST7789 |
| Độ phân giải | 240×320 | 320×240 |
| LVGL | 9.5 | 8.x |
| Touch | esp_lcd_touch_xpt2046 component | Driver XPT2046 bit-bang riêng |
| Wi-Fi | Giữ WifiBoard/provisioning gốc | Tự quản lý AP/STA riêng |
| Input | Touch + BOOT button | Bốn nút GPIO riêng + touch |
| Mục đích | Board profile tích hợp trong Xiaozhi | Overlay cho board ST7789 riêng |

Các GPIO mặc định của extension cũng không khớp pin map đã chọn cho TFT24: nó dùng ST7789 CS/DC/RESET/MOSI/SCK trên GPIO10–14, buzzer GPIO8, touch clock/data trên GPIO16–19 và nút trên GPIO4–7. Trong profile N16R8 TFT24 các nhóm GPIO này đã dành cho LCD/touch/SD và I2S. Copy nguyên sẽ gây xung đột.

## Mã được dùng trong firmware chính

- Board, LCD ILI9341, touch XPT2046, SD SPI, I2S duplex, clock, one-shot alarm, Open-Meteo, Tap Challenge, website admin, wallpaper JPEG và WAV streaming đã nằm trong `main/boards/custom/xiaozhi-s3-n16r8-tft24/`.
- PCM background ring buffer và ưu tiên AI audio đã được tích hợp trong `main/audio/audio_service.*`.
- CMake có khai báo direct dependencies cho component LCD/touch, HTTP và JSON.
- Alarm setup đã được sửa để kiểm tra timer active trước khi stop.

## Mã extension giữ làm tham khảo

Extension có Guess Game, Snake, Caro, preset wallpaper, menu bốn nút, NVS alarm và portal Wi-Fi. Các màn hình LVGL 8 và driver ST7789/touch cũ chưa được port sang LVGL 9 và board ILI9341. Firmware chính hiện có Tap Challenge; không tuyên bố Snake/Caro đã được tích hợp.

## Lệnh kiểm tra đã chạy

- `python3 scripts/verify_s3_n16r8_tft24.py` — PASS.
- `python3 -m unittest discover -s scripts/tests -q` — 110/110 PASS.
- `python3 scripts/build.py --list-boards` — board custom có trong danh sách.
- `python3 scripts/build.py --list-languages` — `vi-VN` có trong danh sách.
- Lệnh build mục tiêu đã thử, nhưng dừng trước CMake/compile do không có `idf.py` và `IDF_PATH`. Vì vậy chưa thể báo cáo compile success hoặc tạo firmware `.bin`.

## Phần còn cần làm trước khi coi là firmware sẵn nạp

1. Build trong ESP-IDF 6.0.1+ (khuyến nghị release/v6.1), xử lý lỗi compile/link phát hiện ra.
2. Xác minh mã IC LCD/touch của module; điều chỉnh ILI9341/XPT2046 nếu cần.
3. Xác minh pin map với chính bo ESP32-S3 N16R8, không chỉ với ảnh module LCD.
4. Kiểm tra thật trên phần cứng: LCD orientation/colors, touch calibration, SD, mic capture, speaker playback, AI duplex, weather/Wi-Fi, wallpaper upload và OTA.
5. Chỉ sau khi build thành công mới cung cấp `.bin` và bản đồ offset nạp tương ứng.
