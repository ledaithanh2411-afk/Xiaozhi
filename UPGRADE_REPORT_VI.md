# BÁO CÁO NÂNG CẤP SOURCE – ESP32-S3 N16R8 TFT24

**Bản nâng cấp:** v6.0 reliability patch (dựa trên source Xiaozhi ESP32 v2.5.2)  
**Ngày kiểm tra:** 27/11/2026

## 1. Phạm vi nâng cấp

Giữ nguyên nền tảng Xiaozhi, board profile `custom/xiaozhi-s3-n16r8-tft24`, ST7789 240×320 không cảm ứng, nút điều hướng GPIO21, INMP441/MAX98357A, microSD, website quản trị và điều khiển từ xa. Thay đổi tập trung vào tính ổn định, kiểm tra dữ liệu đầu vào và xử lý đồng thời.

## 2. Thay đổi trong bản này

- **HTTP admin:** đọc đủ toàn bộ request body thay vì giả định một lần nhận là đủ; giới hạn kích thước JSON; kiểm tra tọa độ thời tiết là số hữu hạn và nằm trong phạm vi latitude/longitude hợp lệ.
- **Ảnh nền:** thay ảnh theo cơ chế tạm/backup; giải mã JPEG và tạo ảnh LVGL thành công mới chốt thay thế; nếu ảnh hỏng hoặc không đủ bộ nhớ thì thử phục hồi ảnh cũ. Không tự format thẻ SD khi mount thất bại.
- **Báo thức:** báo thức một lần không bị khôi phục thành báo thức ngày hôm sau sau khi reboot; chỉ báo thức hằng ngày được lưu để khôi phục. Bổ sung kiểm tra deadline và generation để hạn chế callback cũ chạy nhầm khi người dùng đặt/hủy báo thức mới.
- **Điều khiển từ xa:** bảo vệ trạng thái URL/token/task bằng mutex; tạo JSON command bằng cJSON thay cho ghép chuỗi; đồng bộ lưu token với URL máy chủ; khi dừng client sẽ chờ task HTTPS thoát trước khi hủy đối tượng.
- **Kiểm tra GPIO:** script verify đọc trực tiếp các `#define` trong `config.h`, so khớp map mong đợi và phát hiện trùng GPIO ở các chân độc lập. Các đường SPI dùng chung cho LCD/microSD vẫn được cho phép.

## 3. Kết quả kiểm tra đã thực hiện

| Hạng mục | Kết quả |
|---|---|
| `python scripts/verify_s3_n16r8_tft24.py` | PASS |
| `python -m unittest discover -s scripts/tests -q` | PASS – 110 tests |
| Kiểm tra phân vùng 16 MB | PASS – không chồng lấn, kết thúc tại `0x1000000` |
| Phân vùng assets | PASS – 8 MB |
| Build bằng ESP-IDF | CHƯA THỰC HIỆN – môi trường kiểm tra không có `idf.py` và `IDF_PATH` |
| Firmware `.bin` | CHƯA TẠO – cần build thật bằng ESP-IDF 6.0.1 trở lên |

PASS của bộ test Python không thay thế cho compile, flash hoặc thử nghiệm trên phần cứng.

## 4. Cấu hình phần cứng đang được source này sử dụng

| Chức năng | GPIO |
|---|---|
| LCD ST7789 SPI | SCLK 12, MOSI 11, MISO 13, CS 10, DC 9, RESET 8, LED 7 |
| microSD SPI | chung SCLK 12, MOSI 11, MISO 13; CS 4 |
| I2S INMP441 + MAX98357A | BCLK 16, WS 17, mic DIN 18, speaker DOUT 15 |
| Nút ngoài | GPIO21 nối GND |
| Nút BOOT | GPIO0 |

**Cảnh báo quan trọng:** Đây là map được khai báo trong source, chưa phải sơ đồ đã đo xác nhận trên PCB. Map audio này khác với một sơ đồ từng được trao đổi trước đó (BCLK/WS/SD phía mic GPIO41/42/40 và audio amplifier GPIO39/38/37). Không đấu dây theo hai sơ đồ lẫn nhau. Phải chọn đúng một map và xác minh chân thực tế trước khi cấp nguồn.

Ngoài ra, firmware này khởi tạo **ST7789**. Màn hình chỉ có độ phân giải 240×320 chưa đủ để kết luận nó là ST7789; nếu module thực tế là ILI9341 hoặc controller khác thì cần đổi driver tương ứng trước khi flash. Đây là điểm đặc biệt cần xác minh nếu màn trước đó từng trắng/tối.

## 5. Build trên Windows 10

Cần cài ESP-IDF **6.0.1 trở lên** đúng theo `main/idf_component.yml`, sau đó mở terminal ESP-IDF đã kích hoạt môi trường và chạy tại thư mục source:

```bat
python scripts\build.py custom/xiaozhi-s3-n16r8-tft24 --name xiaozhi-s3-n16r8-tft24 --language vi-VN
```

Sau khi build thành công, dùng cổng COM thực tế:

```bat
idf.py -p COMx flash monitor
```

Nếu muốn kiểm tra lại trước khi build:

```bat
python scripts\verify_s3_n16r8_tft24.py
python -m unittest discover -s scripts/tests -q
```

## 6. Lưu ý vận hành

- Tính năng tải ảnh nền cần thẻ microSD đã mount và ảnh JPEG không quá 700 KB.
- Trình phát nhạc trực tuyến trong source hỗ trợ WAV PCM16 24 kHz mono/stereo; không được hiểu là đã hỗ trợ MP3/AAC/HLS.
- Website admin dùng HTTP trong LAN, token lấy từ log serial. Không port-forward cổng 80 ra Internet và không chia sẻ token.
- Báo thức theo giờ cần thời gian hệ thống đồng bộ NTP.
- Chưa thể khẳng định màn hình, audio hoặc SD hoạt động trên phần cứng cho đến khi kiểm tra đúng controller, GPIO thực tế và nạp thử.
