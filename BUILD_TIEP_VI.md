# Build tiếp — source đã tối ưu (chưa có .bin)

## Đã sửa trong source này
- Sửa handler `/api/music/stop` (biến `text` không tồn tại → lỗi compile).
- HTTP admin: 16 URI handlers, stack 16 KB, timeout upload 30s.
- Remote control task stack 20 KB (HTTPS poll).
- Online WAV task stack 16 KB.
- Báo thức: NVS / LVGL / OGG chuyển sang Application::Schedule (tránh crash esp_timer).
- SPI TFT 26 MHz, queue depth 4 (ổn định hơn 40 MHz trên dây jumper).
- CONFIG_ESP_TIMER_TASK_STACK_SIZE=8192.

## Build trên máy có ESP-IDF ≥ 6.0.1 (khuyến nghị 6.1.x)

```bash
. $IDF_PATH/export.sh   # hoặc source export.sh trong thư mục esp-idf
cd workfw
python3 scripts/build.py custom/xiaozhi-s3-n16r8-tft24 --name xiaozhi-s3-n16r8-tft24 --language vi-VN
```

Hoặc: `bash scripts/build_s3_n16r8_tft24.sh`

## Nạp (sau khi build xong)

```bash
cd build
esptool.py --chip esp32s3 -p COMx -b 921600 write_flash \
  0x0 bootloader/bootloader.bin \
  0x8000 partition_table/partition-table.bin \
  0x20000 xiaozhi-s3-n16r8-tft24.bin \
  0x800000 assets.bin
```

File gộp (nếu có `merged-binary.bin`):

```bash
esptool.py --chip esp32s3 -p COMx -b 921600 write_flash 0x0 merged-binary.bin
```

## Lưu ý
- Đây là **source đã sửa**, không phải firmware đã compile.
- Session build trước đã mất; không còn thư mục `build/` dở dang để tiếp tục incremental.
