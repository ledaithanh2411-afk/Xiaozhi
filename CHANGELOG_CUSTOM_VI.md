# Ghi chú bản chuẩn bị cho phần cứng ESP32-S3 N16R8 TFT 2.4

## Đã cập nhật trong gói này
- Bật `BOARD_HAS_TOUCH=1` để khởi tạo XPT2046.
- Giữ driver ST7789 240x320.
- Giữ cấu hình âm thanh INMP441 + MAX98357A full-duplex I2S (GPIO 16/17/18/15).
- Đồng bộ tài liệu để không còn mô tả LCD là ILI9341 hoặc touch mặc định tắt.
- Giữ nguyên lõi Xiaozhi, OTA, MCP, microSD, ảnh nền JPEG qua trang quản trị, đồng hồ, thời tiết, báo thức, phát WAV và game Tap Challenge có sẵn trong source.

## GPIO đang cấu hình
- LCD: SCLK 12, MOSI 11, MISO 13, CS 10, DC 9, RESET 8, BL 7.
- XPT2046: CLK 12, DIN 11, DO 13, CS 6, IRQ 5.
- microSD: SPI chung, CS 4.
- Audio: BCLK 16, WS 17, INMP441 SD 18, MAX98357A DIN 15.

## Chưa được xác minh
- GPIO là cấu hình đấu nối theo profile này; cần bảo đảm dây thực tế đúng từng chân.
- Chưa có ESP-IDF trong môi trường đóng gói nên chưa compile được firmware `.bin`.
- Chưa thử trên bo thật, chưa xác nhận hiệu chuẩn/chiều trục cảm ứng.
- Giao diện hiện có trong source là UI Xiaozhi gốc cùng các widget đồng hồ/game và tính năng web admin; **chưa phải launcher 6 ứng dụng kiểu AtlasCube**. Không quảng cáo đây là bản giao diện kết hợp hoàn chỉnh.
