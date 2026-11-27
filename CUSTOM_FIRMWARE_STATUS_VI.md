# Xiaozhi ESP32 v2.5.2 – Custom ESP32-S3 N16R8 TFT 2.4 inch

## Cấu hình board

- Source gốc: `78/xiaozhi-esp32` v2.5.2, commit `49b4380b3faa0ceadd28a3e78aaf0f311c46c57e`.
- Board mới: `custom/xiaozhi-s3-n16r8-tft24`.
- Target: ESP32-S3; Flash 16 MB; PSRAM cấu hình Octal 80 MHz.
- LCD driver được chọn trong code: ILI9341, SPI, 240×320.
- Touch driver được chọn trong code: XPT2046 qua SPI.
- Thẻ microSD dùng SDSPI, chung bus SCLK/MOSI/MISO với LCD và touch.
- Âm thanh: INMP441 (RX) + MAX98357A (TX), I2S full-duplex, slot mono LEFT, 24 kHz.

## Tính năng đã thêm vào source

1. Board profile, menu Kconfig và CMake registration cho board mới; các board khác giữ nguyên profile.
2. Khởi tạo ILI9341, PWM backlight, touch XPT2046 và microSD FATFS.
3. Đồng hồ số trên màn hình; MCP tool `self.clock.now`.
4. Báo thức một lần theo số phút, điều khiển qua MCP `self.alarm.set` / `self.alarm.cancel` và website.
5. Thời tiết hiện tại từ Open-Meteo qua MCP `self.weather.current` và website.
6. Mini game Tap Challenge dùng touch TFT và điều khiển mở game qua MCP/website.
7. Website quản trị HTTP nội bộ, có token được in trong log serial: upload ảnh JPEG, bật/tắt nhạc nền, đặt báo thức, tra thời tiết, mở trò chơi.
8. Ảnh JPEG tải lên được lưu tại `/sdcard/wallpaper.jpg`, giải mã qua `jpeg_to_image` có sẵn trong source Xiaozhi sang RGB565 rồi hiển thị trên LVGL.
9. Bộ đệm PCM nền giới hạn kích thước nằm trong `AudioService`; AI audio được ưu tiên, nhạc nền giảm âm lượng khi có tiếng AI. Phát URL HTTP(S) dạng WAV PCM16 24 kHz, mono/stereo.
10. Giữ nguyên app, giao thức, xử lý giọng nói, MCP và OTA gốc của Xiaozhi.

## Giới hạn chức năng hiện tại

- Phát nhạc online hiện chỉ hỗ trợ WAV PCM16 chuẩn 24 kHz mono/stereo. Chưa tích hợp bộ giải mã MP3/AAC, HLS, danh sách phát streaming hoặc DRM.
- Báo thức là báo thức một lần theo số phút, chưa có lịch lặp và chưa lưu qua khởi động lại.
- Website dùng HTTP (không TLS) và token in trên serial; chỉ dùng trong LAN tin cậy, không mở port ra Internet, không chia sẻ token.
- Ảnh nền lưu trên microSD; cần thẻ đã mount. Ảnh JPEG tối đa 700 KB; nên dùng ảnh 240×320 để vừa màn hình và tiết kiệm PSRAM.
- Thời tiết cần Wi-Fi/Internet và tọa độ latitude/longitude hợp lệ.

## Pinout được dùng trong profile

**Đây là sơ đồ đấu dây đề xuất**, vì ảnh module TFT không thể hiện đường nối tới GPIO của bo ESP32-S3. Phải nối đúng các chân sau hoặc sửa `config.h` theo bo thực tế:

| Tín hiệu | GPIO |
|---|---:|
| SPI SCLK / LCD SCK / Touch T_CLK / SD_SCK | 12 |
| SPI MOSI / LCD SDI / Touch T_DIN / SD_MOSI | 11 |
| SPI MISO / LCD SDO / Touch T_DO / SD_MISO | 13 |
| LCD CS / DC / RESET / LED | 10 / 9 / 8 / 7 |
| Touch T_CS / T_IRQ | 6 / 5 |
| SD_CS | 4 |
| I2S BCLK / WS | 16 / 17 |
| INMP441 SD (I2S DIN) | 18 |
| MAX98357A DIN (I2S DOUT) | 15 |
| BOOT button | 0 |

INMP441: VDD 3V3, GND GND, SCK GPIO16, WS GPIO17, SD GPIO18, L/R GND. MAX98357A: BCLK GPIO16, LRC GPIO17, DIN GPIO15, GND chung; VIN theo thông số breakout (nhiều module nhận 5 V, cần kiểm tra đúng module). Loa nối SPK+ và SPK−, không nối SPK− xuống GND.

**Nhận dạng IC chưa được xác nhận bằng ảnh cận mã chip.** Code đang chọn ILI9341 và XPT2046 dựa trên kiểu module/nhãn chân phổ biến. Nếu LCD thực tế dùng controller khác hoặc touch không phải XPT2046 thì cần đổi driver tương ứng trước khi nạp.

## Build và nạp

Dùng ESP-IDF 6.0.1 trở lên; khuyến nghị nhánh `release/v6.1`. Mở terminal ESP-IDF, chạy `export.sh`, vào thư mục gốc source rồi chạy:

```bash
python3 scripts/build.py custom/xiaozhi-s3-n16r8-tft24 --name xiaozhi-s3-n16r8-tft24 --language vi-VN
```

Sau khi lệnh build thành công, nạp và mở serial monitor (thay `PORT` bằng cổng thật):

```bash
idf.py -p PORT flash monitor
```

Chọn board tương ứng trong menuconfig nếu build bằng quy trình menuconfig thủ công. Bảng phân vùng dự án được giữ nguyên tại `partitions/v2/16m.csv`.

## Kiểm tra đã thực hiện trong phiên tạo gói

- `python3 scripts/verify_s3_n16r8_tft24.py`: PASS.
- `python3 -m unittest discover -s scripts/tests -q`: 110/110 PASS.
- `python3 scripts/build.py --list-boards`: board mới xuất hiện trong danh sách.
- `python3 scripts/build.py --list-languages`: có `vi-VN`.
- Phân vùng: không chồng lấn; OTA0/OTA1 mỗi slot 0x3F0000; `assets` 0x800000 bytes; kết thúc tại 0x1000000 (16 MB).
- **Chưa compile firmware và chưa sinh `.bin` trong môi trường tạo gói** vì môi trường này không cài `idf.py` và `IDF_PATH` chưa được thiết lập. Chưa có kiểm thử vật lý với đúng bo ESP32-S3, LCD, touch, SD, mic và ampli.

## Cập nhật tích hợp từ gói extension và kiểm tra bổ sung (2026-11-14)

- Đã đối chiếu `xiaozhi-esp32-ext`: gói này nhắm ST7789 320×240, LVGL 8, menu 4 nút và pinout khác. Không đưa source extension vào CMake firmware chính vì sẽ trùng driver LCD/touch, quản lý Wi-Fi và không tương thích trực tiếp với LVGL 9.5. Bản gốc được lưu trong `extras/xiaozhi-esp32-ext-original-reference.zip`.
- Bổ sung direct CMake dependencies cho `esp_lcd`, `espressif__esp_lcd_ili9341`, `espressif__esp_lcd_touch`, `atanisoft__esp_lcd_touch_xpt2046`, `esp_http_server`, `esp_http_client`, `json`, `sdmmc`.
- Sửa `SetAlarm()` để kiểm tra `esp_timer_is_active()` trước khi dừng timer, tránh xử lý lỗi khi đặt báo thức lần đầu.
- Bổ sung include tường minh cho cJSON và FreeRTOS trong board source.
- Build mục tiêu đã thử lại nhưng dừng trước bước compile do thiếu `idf.py`/`IDF_PATH`. Không có `.bin`.


## Cập nhật bản quản trị v3

- Web admin: preview ảnh JPEG, cảnh báo kích thước 700 KB, giao diện responsive hơn.
- Alarm: HH:MM + một lần/hằng ngày + hủy; MCP vẫn giữ alarm theo số phút để tương thích.
- Alarm dùng giờ `Asia/Ho_Chi_Minh` và yêu cầu NTP đã đồng bộ.
- Đã chạy lại kiểm tra cấu trúc board, GPIO và partition: OK.
- Chưa có compile `.bin` trong môi trường hiện tại vì không có ESP-IDF toolchain; cần build trên máy Windows có ESP-IDF 6.0.1+ / 6.1 để xác nhận cuối.
