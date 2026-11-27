# Hướng dẫn Build & Nạp Firmware — Xiaozhi ESP32-S3 N16R8 + TFT 2.4" ST7789

> Board profile: `custom/xiaozhi-s3-n16r8-tft24`
> Phần cứng: ESP32-S3 N16R8 (16 MB Flash + 8 MB PSRAM Octal) + INMP441 + MAX98357A + TFT 2.4" ST7789 240×320 (SPI, không có cảm ứng, có khe microSD) + nút nhấn ngoài GPIO21.

---

## 1. Bảng đấu dây (bắt buộc khớp chính xác)

| Thiết bị        | Chân module        | GPIO ESP32-S3 | Ghi chú |
|-----------------|--------------------|---------------|---------|
| **TFT ST7789**  | SCK / CLK          | GPIO12        | SPI2 chung |
|                 | SDA / MOSI / DIN   | GPIO11        | |
|                 | SDO / MISO         | GPIO13        | Dùng chung với SD |
|                 | CS                 | GPIO10        | |
|                 | DC / AO / RS       | GPIO9         | |
|                 | RES / RST          | GPIO8         | |
|                 | BL / LED / K       | GPIO7         | PWM backlight |
|                 | VCC                | 3V3           | |
|                 | GND                | GND           | |
| **microSD**     | CS                 | GPIO4         | Chung SPI2 (SCK/MOSI/MISO) |
| **INMP441 (mic)**| SCK / BCLK        | GPIO16        | I2S full-duplex |
|                 | WS / L/R CLK       | GPIO17        | |
|                 | SD / DOUT          | GPIO18        | Dữ liệu mic vào ESP |
|                 | **L/R**            | **GND**       | ⚠️ BẮT BUỘC nối xuống GND (kênh LEFT) — nếu treo cao mic sẽ im lặng |
|                 | VDD                | 3V3           | |
|                 | GND                | GND           | |
| **MAX98357A (amp)**| BCLK             | GPIO16        | Chung với mic |
|                 | LRC / WS           | GPIO17        | Chung với mic |
|                 | DIN / SD           | GPIO15        | Dữ liệu ra loa |
|                 | SD (shutdown)      | để trống / 3V3| Im lặng khi kéo xuống GND |
|                 | GAIN               | GND hoặc trống| 9 dB / 12 dB |
|                 | Vin                | 5V (khuyến nghị) hoặc 3V3 | Loa 4Ω 2W |
|                 | GND                | GND           | |
| **Nút BOOT**    | BOOT / IO0         | GPIO0         | Có sẵn trên dev board |


> **Nút điều khiển ngoài:** dùng nút nhấn thường hở (momentary). Nối một chân vào GPIO21, chân còn lại vào GND. Không cần điện trở kéo ngoài (pull-up nội đã bật). Nhấn ngắn: mở/chuyển mục; nhấn đúp: chọn; giữ lâu: đóng menu. GPIO21 phải có trên header board của mày trước khi đấu. Nút BOOT GPIO0 vẫn giữ chức năng Xiaozhi ban đầu.


---

## 2. Cách build (Linux / WSL2 / macOS)

### 2.1 Cài ESP-IDF v6.0.2+ (lần đầu)
```bash
sudo apt install git wget flex bison gperf python3 python3-pip python3-venv cmake ninja-build ccache libffi-dev libssl-dev dfu-util
cd ~
git clone -b v6.0.2 --depth 1 --recursive https://github.com/espressif/esp-idf.git esp-idf-v6.0.2
# Nếu tag v6.0.2 chưa có, dùng: git clone -b release/v6.1 --depth 1 --recursive ...
cd ~/esp-idf-v6.0.2
./install.sh esp32s3
. ./export.sh
```

### 2.2 Build firmware
```bash
cd <thư mục source đã sửa>
bash scripts/build_s3_n16r8_tft24.sh
# Tương đương: python3 scripts/build.py custom/xiaozhi-s3-n16r8-tft24 --name xiaozhi-s3-n16r8-tft24 --language vi-VN
```
Kiểm tra tĩnh trước khi build (không cần IDF):
```bash
python3 scripts/verify_s3_n16r8_tft24.py
```

Kết quả build nằm trong `build/` (xem mục 4 để biết offset nạp).

---

## 3. Nạp firmware

### Cách A — dùng idf.py (đơn giản nhất, đã có IDF)
```bash
. ~/esp-idf-v6.0.2/export.sh
cd <thư mục source>
idf.py -p /dev/ttyACM0 flash monitor     # hoặc /dev/ttyUSB0
# Thoát monitor: Ctrl+]
```
> Board ESP32-S3 dev kit 2 cổng USB-C dùng cổng **USB (UART/JTAG)** tự động vào chế độ download. Nếu không nhận, giữ nút **BOOT** (GPIO0) rồi bấm RESET.

### Cách B — dùng esptool.py (nạp file .bin thủ công, không cần IDF)
```bash
pip install esptool
cd build
esptool.py --chip esp32s3 -p /dev/ttyACM0 -b 921600 --before=default_reset --after=hard_reset write_flash \
  0x00000 bootloader/bootloader.bin \
  0x08000 partition_table/partition-table.bin \
  0x20000 xiaozhi-s3-n16r8-tft24.bin \
  0x800000 assets.bin
```
> `assets.bin` (SPIFFS 8 MB chứa font/emoji/model) chỉ cần nạp lần đầu hoặc khi thay đổi tài nguyên; các lần cập nhật sau chỉ cần nạp `0x20000 <app>.bin`.

### Cách C — gộp thành 1 file duy nhất (dễ chia sẻ)
```bash
esptool.py --chip esp32s3 merge_bin -o xiaozhi-s3-n16r8-tft24-full.bin \
  --flash_mode qio --flash_size 16MB --flash_freq 80m \
  0x00000 bootloader/bootloader.bin \
  0x08000 partition_table/partition-table.bin \
  0x20000 xiaozhi-s3-n16r8-tft24.bin \
  0x800000 assets.bin
# Nạp file gộp:
esptool.py --chip esp32s3 -p /dev/ttyACM0 -b 921600 write_flash 0x0 xiaozhi-s3-n16r8-tft24-full.bin
```
> ⚠️ File gộp ~10-12 MB; nạp chậm. Khuyến nghị nạp riêng (Cách B) để cập nhật nhanh.

---

## 4. Bảng offset nạp (theo `partitions/v2/16m.csv`)

| File                     | Offset   | Kích thước phân vùng |
|--------------------------|----------|----------------------|
| bootloader.bin           | 0x000000 | (bootloader) |
| partition-table.bin      | 0x008000 | |
| (nvs)                    | 0x009000 | 16 KB |
| (otadata)                | 0x00d000 | 8 KB |
| (phy_init)               | 0x00f000 | 4 KB |
| app (ota_0)              | 0x020000 | 0x3F0000 ≈ 3.94 MB |
| app (ota_1, OTA backup)  | 0x410000 | 0x3F0000 ≈ 3.94 MB |
| assets (SPIFFS)          | 0x800000 | 8 MB |
| **Kết thúc flash**       | 0x1000000 | 16 MB |

Flash mode: **QIO 80 MHz**, PSRAM **Octal 80 MHz** (đã đặt trong `sdkconfig.defaults` + `sdkconfig.defaults.esp32s3`).

---

## 5. Sử dụng sau khi nạp

1. Mở Serial Monitor (115200 baud), xem dòng `Admin token: <số>` — dùng để đăng nhập trang quản trị.
2. Lần đầu: giữ nút **BOOT** ~2 giây khi khởi động → vào chế độ cấu hình WiFi, kết nối vào AP `Xiaozhi-XXXX` và mở `192.168.4.1` để nhập WiFi + token server AI (xem tài liệu xiaozhi-esp32).
3. Sau khi có mạng, vào `http://<ip-cua-thiet-bi>` để: tải ảnh nền JPEG (lưu vào microSD `/sdcard/wallpaper.jpg`), phát nhạc WAV online, đặt báo thức, xem thời tiết, mở game.
4. Nói "**Nhỉ Tiểu Trí**" (hoặc từ đánh thức đã cấu hình) để bắt đầu trò chuyện AI.

---

## 6. Xử lý lỗi thường gặp sau khi nạp

| Triệu chứng | Nguyên nhân & cách sửa |
|---|---|
| Màn hình trắng / không có gì | Kiểm tra chân RST=GPIO8, DC=GPIO9, CS=GPIO10; đo BL=GPIO7 có cao (backlight bật). Đảo `DISPLAY_INVERT_COLOR` trong config.h nếu màu ngược. |
| Ảnh ngược / lật | Đảo `DISPLAY_MIRROR_X` / `DISPLAY_MIRROR_Y`; muốn ngang đặt `DISPLAY_SWAP_XY=true` và đổi WIDTH=320 HEIGHT=240. |
| Mic không nhận tiếng | **INMP441 chân L/R phải nối GND** (kênh LEFT). Kiểm tra SCK=16, WS=17, SD=18. |
| Loa không tiếng | MAX98357 chân SD (shutdown) không được nối GND; dùng nguồn 5V cho amp; kiểm tra DIN=15. |
| Menu không phản hồi | Kiểm tra nút nối GPIO21-GND, chân GPIO21 có trên board và nút là loại thường hở. |
| microSD không nhận | Dùng thẻ FAT32 ≤32 GB; kiểm tra CS=GPIO4; không cần thẻ vẫn chạy bình thường (chỉ mất ảnh nền). |
| App quá lớn, không nhét vào ota_0 | Tắt bớt tính năng trong `sdkconfig` (LVGL widgets, emoji collection) hoặc giảm `DEFAULT_EMOJI_COLLECTION` trong `main/CMakeLists.txt` mục board này. |
| Không vào được chế độ download | Giữ BOOT (GPIO0) rồi bấm RESET; dùng cáp USB dữ liệu (không phải cáp chỉ sạc). |

---

## 7. Các file đã sửa trong bản này (so với bản merge gốc)

1. `main/boards/custom/xiaozhi-s3-n16r8-tft24/config.h` — cấu hình `BOARD_HAS_TOUCH=0` và nút ngoài GPIO21, ghi chú L/R mic, ghi chú xoay/màu màn hình ST7789.
2. `main/boards/custom/xiaozhi-s3-n16r8-tft24/xiaozhi_s3_n16r8_tft24.cc` — đổi driver `esp_lcd_new_panel_ili9341` → `esp_lcd_new_panel_st7789` (khớp phần cứng ST7789); bỏ include `esp_lcd_ili9341.h`; tắt hẳn khởi tạo cảm ứng và thêm menu điều khiển bằng nút ngoài GPIO21 (nhấn ngắn/đúp/giữ).
3. `main/Kconfig.projbuild` — mô tả board đúng (ST7789 + nút nhấn ngoài).
4. `scripts/verify_s3_n16r8_tft24.py` — kiểm tra `BOARD_HAS_TOUCH=0`, GPIO21 và driver ST7789.

Audio (INMP441/MAX98357 full-duplex 24 kHz), partition 16 MB, PSRAM octal, và các tính năng (đồng hồ, báo thức, thời tiết, nhạc WAV, game, web admin) đã đúng và giữ nguyên.
