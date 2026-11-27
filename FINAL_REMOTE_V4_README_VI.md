# Xiaozhi ESP32-S3 N16R8 + ST7789 2.4 — Remote Final V4

## Đã sửa

- Giữ nguyên AI Xiaozhi/WebSocket/OTA/MCP của firmware nền.
- Giữ đúng GPIO theo sơ đồ:
  - ST7789: SCLK 12, MOSI 11, CS 10, DC 9, RST 8, BL 7.
  - INMP441: BCLK 16, WS 17, SD 18.
  - MAX98357A: BCLK 16, LRC 17, DIN 15.
  - microSD CS 4.
  - Nút vật lý GPIO21 → GND.
- Web LAN vẫn có để cấu hình cứu hộ.
- Thêm **remote-control-server** + web cố định.
- ESP tự kết nối server qua HTTPS bằng polling 2 giây/lần; không cần mở port router.
- ESP tự đăng ký bằng Device ID + mã ghép nối 6 số.
- Lưu URL server, token, mã ghép nối vào NVS.
- Wallpaper từ xa: server lưu JPEG rồi gửi URL cho ESP tải về microSD.
- Báo thức HH:MM, một lần/hằng ngày, lưu qua reboot.
- Âm báo: Success / Popup / Exclamation.
- Lệnh từ xa: alarm, alarm sound, wallpaper, WAV music, stop music, weather request, game, reboot.
- Web remote có trạng thái online/offline và hàng đợi lệnh.

## Cần làm trước khi dùng remote

Server là thành phần bắt buộc nếu muốn điều khiển từ Internet. Firmware không thể tự tạo một website công khai trên Internet.

1. Deploy `remote-control-server` lên một host có HTTPS.
2. Lấy URL cố định, ví dụ `https://remote.example.com`.
3. Lần đầu, vào web LAN của ESP một lần và nhập URL server ở mục **Điều khiển từ xa**.
4. Lấy Device ID + mã ghép nối 6 số.
5. Mở web remote và nhập hai thông tin đó.
6. Từ đó ESP tự reconnect sau reboot.

Nếu chưa cấu hình server URL thì remote bị tắt; firmware và web LAN vẫn hoạt động.

## Build

Môi trường source yêu cầu ESP-IDF >= 6.0.1 theo `main/idf_component.yml`.

```powershell
idf.py set-target esp32s3
idf.py build
idf.py -p COMx flash monitor
```

Bản ZIP này là **source đã sửa**, chưa phải BIN đã compile trên phần cứng thật. Cần build bằng ESP-IDF trên máy Windows có toolchain ESP32-S3.
