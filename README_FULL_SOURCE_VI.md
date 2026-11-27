# Xiaozhi ESP32 v2.5.2 – Custom ESP32-S3 N16R8 TFT 2.4 inch

Đây là cây mã nguồn Xiaozhi ESP32 v2.5.2 đã được bổ sung board profile `custom/xiaozhi-s3-n16r8-tft24` và các tính năng phụ. Đây là **source để build**, chưa phải file firmware `.bin`.

## Phần cứng mục tiêu

- ESP32-S3, Flash 16 MB, PSRAM 8 MB Octal.
- TFT SPI 2.4 inch ST7789 240×320.
- Không có cảm ứng; điều khiển menu bằng một nút nhấn ngoài GPIO21.
- microSD qua SPI, dùng chung SCLK/MOSI/MISO với LCD, CS riêng.
- INMP441 microphone + MAX98357A amplifier trên I2S full-duplex.

**Cảnh báo tương thích:** màn TFT đang dùng không có cảm ứng. GPIO21 được chọn cho nút nhấn ngoài, cần xác nhận chân này có trên header của board ESP32-S3 trước khi đấu. Không cấp 5 V vào GPIO. Kiểm tra điện áp module MAX98357A theo đúng breakout đang dùng.

## Tính năng có trong nhánh source chính

1. Giữ nguyên lõi Xiaozhi: kết nối AI, hội thoại, giao thức, MCP và OTA gốc.
2. Board profile riêng, không thay đổi profile của board khác.
3. LCD ST7789 240×320, backlight PWM và LVGL 9.
4. Menu phần cứng điều khiển bằng một nút nhấn GPIO21: nhấn ngắn chuyển mục, nhấn đúp chọn, giữ lâu đóng menu.
5. microSD FATFS; không tự format thẻ khi mount thất bại.
6. Audio duplex qua `NoAudioCodecDuplex`: INMP441 RX và MAX98357A TX, 24 kHz mono.
7. Đồng hồ hiển thị; múi giờ `Asia/Ho_Chi_Minh`.
8. Báo thức một lần theo số phút; điều khiển bằng MCP/website.
9. Thời tiết hiện tại qua Open-Meteo, nhập latitude/longitude.
10. Mini game Tap Challenge trên màn hình.
11. Website quản trị HTTP trong LAN: tải JPEG, phát/dừng nhạc WAV, đặt báo thức, xem thời tiết và mở game.
12. Online music subset: HTTP(S) WAV PCM16 24 kHz, mono/stereo; AI được ưu tiên, nhạc nền duck xuống 1/4 mức cấu hình khi có AI playback.
13. Ảnh nền JPEG lưu trên microSD tại `/sdcard/wallpaper.jpg` và giải mã qua helper JPEG đã có trong Xiaozhi.

### Giới hạn đang biết

- Nhạc chỉ hỗ trợ WAV PCM16 chuẩn 24 kHz mono/stereo; chưa có MP3/AAC/HLS/DRM.
- Báo thức là one-shot, chưa có lịch lặp và chưa lưu qua reboot.
- Game tích hợp trong nhánh chính là Tap Challenge. Các game Snake/Caro/Guess trong extension cũ chưa port vì extension dùng LVGL 8, giao diện ST7789 320×240 và bộ nút/chân GPIO khác; không thể copy thẳng vào LVGL 9.5 + ST7789 240×320.
- Website chạy HTTP, không có TLS; chỉ dùng trong LAN tin cậy. Token admin được in trong serial log; không mở port ra Internet và không chia sẻ token.
- Chưa có kiểm thử vật lý trên đúng PCB; cần xác nhận GPIO21 được đưa ra header trước khi đấu nút.

## Cấu hình chân đang chọn

| Tín hiệu | GPIO ESP32-S3 |
|---|---:|
| SPI SCLK / LCD SCK / SD_SCK | 12 |
| SPI MOSI / LCD SDI / SD_MOSI | 11 |
| SPI MISO / LCD SDO / SD_MISO | 13 |
| LCD CS / DC / RESET / LED | 10 / 9 / 8 / 7 |
| Nút nhấn ngoài (một chân GPIO21, chân kia GND) | 21 |
| SD_CS | 4 |
| I2S BCLK / WS | 16 / 17 |
| INMP441 SD → I2S DIN | 18 |
| MAX98357A DIN ← I2S DOUT | 15 |
| BOOT | 0 |

Các bus dùng chung có chủ ý: SPI có clock/data dùng chung và CS riêng; I2S dùng BCLK/WS chung, RX/TX data tách biệt.

## Build trên máy có ESP-IDF

Yêu cầu ESP-IDF **6.0.1 trở lên**, khuyến nghị `release/v6.1`; cần Python, CMake, Ninja và toolchain ESP32-S3 do ESP-IDF cài đặt.

1. Cài ESP-IDF theo hướng dẫn chính thức của Espressif cho ESP32-S3.
2. Mở terminal ESP-IDF đã export môi trường (`IDF_PATH` được thiết lập và gọi được `idf.py`).
3. Vào thư mục gốc của source này.
4. Build bản tiếng Việt:

```bash
python3 scripts/build.py custom/xiaozhi-s3-n16r8-tft24 --name xiaozhi-s3-n16r8-tft24 --language vi-VN
```

Trên Windows dùng `python` thay `python3`, hoặc chạy `BUILD_WINDOWS.bat` từ ESP-IDF PowerShell/Command Prompt.

Sau khi build **thành công**, nối đúng cổng serial và flash theo lệnh hiển thị trong terminal ESP-IDF, hoặc:

```bash
idf.py -p COMx flash monitor
```

Thay `COMx` bằng cổng thực tế (ví dụ `COM5`). Không dùng lệnh flash trước khi build thành công và xác minh đúng GPIO/IC.

## Kiểm tra source

```bash
python3 scripts/verify_s3_n16r8_tft24.py
python3 -m unittest discover -s scripts/tests -q
python3 scripts/build.py --list-boards
python3 scripts/build.py --list-languages
```

Partition table `partitions/v2/16m.csv`: hai OTA slot 0x3F0000 mỗi slot, assets 0x800000, kết thúc tại `0x1000000` (16 MB).

## Kết quả xác minh trong lần đóng gói

- Board/JSON/GPIO/partition verifier: PASS.
- Repository unit tests: 110/110 PASS.
- Board hiện ra trong `--list-boards`; `vi-VN` hiện ra trong `--list-languages`.
- Đã bổ sung khai báo dependency CMake trực tiếp cho `esp_lcd`, ST7789, HTTP server/client và JSON.
- Đã sửa `SetAlarm()` để không gọi `esp_timer_stop()` trên timer chưa active.
- **Firmware build chưa chạy được:** môi trường đóng gói không có `idf.py` hoặc `IDF_PATH`; lệnh build dừng trước bước compile. ZIP không chứa `.bin` và không được coi là đã sẵn nạp.

## Hai gói đầu vào

- `xiaozhi-esp32-v2.5.2-custom-S3-N16R8-TFT24-FULL-SOURCE`: giữ làm nền source chính.
- `xiaozhi-esp32-ext`: được lưu trong `extras/xiaozhi-esp32-ext-original-reference.zip`. Extension gốc dành cho ST7789 320×240, LVGL 8 và GPIO/bộ nút khác. Được giữ làm tham khảo, không được thêm vào CMake build chính để tránh xung đột driver, version LVGL và GPIO.

Xem `MERGE_REPORT_VI.md` để biết những điểm đã sửa và vì sao một số phần extension chưa được port.
