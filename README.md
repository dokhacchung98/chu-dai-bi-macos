# ☸ ChuDaiBiCorner — Hiển Thị Kinh & Chú Phật Góc Màn Hình macOS

Ứng dụng macOS gọn nhẹ (native Swift / AppKit, Universal hỗ trợ **Apple Silicon & Intel**, macOS 13.0+) hiển thị **Kinh & Chú Phật** cuộn mượt 60fps bằng **font thư pháp chữ Nho & chữ in kinh sách dễ đọc** màu vàng cam nhạt, kết hợp **hình Chư Phật / Bồ Tát mờ** và **quầng hào quang vàng nhạt**, luôn nổi trên mọi ứng dụng và **click xuyên qua** để không cản trở công việc hằng ngày.

---

## 📥 Tải Về & Cài Đặt (File `.dmg`)

1. Tải bản cài đặt mới nhất tại trang [**GitHub Releases (`ChuDaiBiCorner-1.0.0.dmg`)**](https://github.com/dokhacchung98/chu-dai-bi-macos/releases/latest).
2. Mở file `.dmg` vừa tải và kéo **`ChuDaiBiCorner.app`** thả vào thư mục **`Applications`**.
3. Mở **`ChuDaiBiCorner`** từ Applications hoặc Spotlight (`Cmd + Space`).
4. *(Nếu macOS báo cảnh báo ứng dụng nguồn mở chưa công chứng ở lần mở đầu tiên)*:
   Mở Terminal và chạy một lần:
   ```bash
   xattr -cr /Applications/ChuDaiBiCorner.app
   open /Applications/ChuDaiBiCorner.app
   ```
5. Bấm vào biểu tượng **☸** trên thanh **Menu Bar** để tùy chỉnh nhanh hoặc chọn **`⚙️ Mở Bảng Cài Đặt...`**.

---

## ✨ Tính Năng Nổi Bật

### 1. Luôn Hiển Thị & Không Cản Trở Thao Tác
- Hiển thị thuần chữ kinh chạy mượt **60fps** không viền, không thanh tiêu đề cửa sổ.
- Nổi cố định trên mọi cửa sổ, mọi màn hình Space và ứng dụng toàn màn hình (`level = .statusBar`), không chiếm Dock.
- Mặc định bật **click xuyên qua** (`ignoresMouseEvents = true`); có thể bật **"Cho phép kéo di chuyển"** để kéo khung tới bất kỳ vị trí nào trên màn hình, sau đó **bỏ tick để khóa click xuyên qua và giữ nguyên đúng vị trí đã kéo** (tự động nhớ sau khi mở lại máy).
- Bộ render phân mảnh ảo (**Chunked Virtual Tile Rendering**) giúp cuộn trọn bộ kinh dài hàng nghìn dòng như *Kinh Địa Tạng (13 Phẩm)* hay *Chú Lăng Nghiêm (554 câu)* mượt mà với mức bộ nhớ thấp.

### 2. 8 Loại Kinh & Chú Phật Giáo Tích Hợp Sẵn
| STT | Kinh / Chú | Chi tiết |
| --- | --- | --- |
| 1 | **Chú Đại Bi** | Đầy đủ Khai Kinh + trọn vẹn **84 câu** phiên âm Hán-Việt chuẩn |
| 2 | **Chú Lăng Nghiêm** | Đầy đủ **5 Đệ** (Đệ Nhất → Đệ Ngũ — trọn vẹn **554 câu**) |
| 3 | **Kinh Địa Tạng Bồ Tát Bổn Nguyện** | Trọn bộ bản dịch HT. Thích Trí Tịnh (**Nghi thức + 13 Phẩm + Hồi hướng**) |
| 4 | **Bát Nhã Ba La Mật Đa Tâm Kinh** | Bản Hán-Việt chuẩn Tam Tạng Huyền Trang |
| 5 | **Chú Vãng Sanh** | Bạt Nhất Thiết Nghiệp Chướng Căn Bản Đắc Sanh Tịnh Độ Đà La Ni |
| 6 | **Chú Dược Sư** | Dược Sư Lưu Ly Quang Như Lai Quán Đảnh Chân Ngôn |
| 7 | **Niệm Phật & Tứ Hoằng Thệ Nguyện** | Danh hiệu Chư Phật & 4 lời nguyện lớn |
| 8 | **Kinh / Chú Tùy Chỉnh (Tự nhập)** | Tự nhập hoặc dán (`Cmd+V`) bài kinh/nguyện bất kỳ trực tiếp trong Cài đặt |

### 3. 10 Hình Nền Chư Phật / Bồ Tát, Ảnh Tùy Chọn & Chế Độ Chỉ Chữ
- **Chư Phật:** Phật Thích Ca Tọa Thiền, Phật A Di Đà Tiếp Dẫn, Phật Dược Sư Lưu Ly Quang, Phật Di Lặc Hoan Hỷ.
- **Chư Bồ Tát:** Quán Thế Âm Bồ Tát, Đại Thế Chí Bồ Tát, Địa Tạng Vương Bồ Tát, Văn Thù Sư Lợi Bồ Tát, Phổ Hiền Bồ Tát.
- **Khác:** Hoa Sen & Hào Quang Pháp Luân, **Ảnh tùy chọn từ máy tính** (tự bo mềm viền trong suốt), hoặc **Không có hình nền (Chỉ hiện chữ)**.

### 4. 8 Font Chữ Tiếng Việt (Từ Siêu Dễ Đọc Đến Thư Pháp Chữ Nho)
Toàn bộ font đã kiểm tra đủ 100% bảng mã Unicode tiếng Việt (`0` lỗi dấu):
- **Kinh Thư Cổ Điển** (`Charm-Bold` — mềm mại, rất dễ đọc)
- **Chữ In Kinh Sách** (`Spectral-SemiBold` — rõ nét nhất cho kinh dài)
- **Hán Phong Khải Thư** (`LFHYHuaGuan` — nét Khải Thư chữ Nho thẳng, dễ nhìn)
- **Bút Lông Thanh Thoát** (`Sriracha` — nét bút gọn gàng)
- **Thư Pháp Khắc Gỗ** (`Merienda` — đậm, sắc nét)
- **Thư Pháp Ông Đồ** (`ThuphapXuan`), **Thư Pháp Thành Công**, **Nghịch Thủy Hàn**

### 5. 5 Màu Quầng Nền Hào Quang & Thanh Trượt (Slider) Trực Tiếp
- **Màu quầng nền:** *Vàng nhạt (Hào quang Phật)* *(mặc định)*, *Vàng kem dịu*, *Vàng cam ấm*, *Nâu đồng trầm*, *Đen trầm*.
- **Thanh trượt chỉnh live 60fps** (đồng bộ cả trên **Menu Bar ☸** lẫn cửa sổ **Cài Đặt**, tự lưu vào `UserDefaults`):
  - **Kích thước chung** (`60% – 175%`), **Chiều rộng khung** (`220 – 680 px`), **Chiều cao khung** (`240 – 880 px`)
  - **Cỡ chữ Kinh** (`14 – 42 pt`) & **Tốc độ chạy chữ** (`6 – 60`)
  - **Độ đậm Hình Phật** (`0% – 100%`), **Độ đậm Chữ Kinh** (`15% – 100%`), **Độ đậm Quầng Nền** (`0% – 100%`)

---

## 🛠️ Tự Build & Đóng Gói `.dmg` Từ Mã Nguồn

Yêu cầu: macOS 13.0+ đã cài Command Line Tools (`xcode-select --install`).

```bash
# 1. Build ứng dụng Universal (arm64 + x86_64) → ChuDaiBiCorner.app
./build.sh

# 2. Chạy ứng dụng ngay
./run.sh

# 3. Mở nhanh cửa sổ Cài đặt từ dòng lệnh
./scripts/open_settings.sh

# 4. Đóng gói file cài đặt DMG → dist/ChuDaiBiCorner-1.0.0.dmg
./package_dmg.sh 1.0.0

# 5. Tắt ứng dụng
./stop.sh
```

## 📁 Cấu Trúc Dự Án

```text
.
├── Sources/
│   ├── main.swift                      # OverlayWindow, thanh Menu Bar ☸ & inline sliders
│   ├── SutraScrollView.swift           # Bộ render phân mảnh ảo 60fps, quầng hào quang & nền Phật
│   ├── SettingsWindowController.swift  # Cửa sổ cài đặt giao diện dark-gold native macOS
│   ├── AppSettings.swift               # Lưu cấu hình UserDefaults & đồng bộ thời gian thực
│   └── ChuDaiBiText.swift              # Danh mục 8 loại kinh & trình đọc tệp kinh trọn bộ
├── Assets/                             # Ảnh gốc Chư Phật / Bồ Tát độ phân giải cao
├── Fonts/                              # 8 bộ font chữ tiếng Việt chuẩn Unicode
├── Texts/                              # Văn bản chuẩn hóa Chú Lăng Nghiêm (5 Đệ) & Kinh Địa Tạng (13 Phẩm)
├── scripts/
│   ├── generate_icon.swift             # Tạo AppIcon.icns biểu tượng Pháp Luân & Hoa Sen vàng
│   ├── prepare_buddha.swift            # Xử lý nền trong suốt bo mềm & tông vàng ánh kim
│   ├── fetch_sutras.py                 # Tải & chuẩn hóa văn bản kinh (NFC, 0 lỗi glyph)
│   └── open_settings.sh                # Mở nhanh cửa sổ Cài đặt qua IPC
├── Info.plist
├── build.sh                            # Build Universal binary (arm64 + x86_64) + codesign
├── package_dmg.sh                      # Đóng gói ChuDaiBiCorner-<version>.dmg + SHA-256
├── run.sh / stop.sh
└── README.md
```
