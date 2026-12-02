<div align="center">
  <img src="crates/gui/assets/icon256.png" alt="FlexASIO-RS Logo" width="96" />
  <h1>FlexASIO-RS</h1>
  <p><strong>Driver ASIO-to-WASAPI 64-bit & Giao diện cấu hình thuần Rust cho Windows 10 21H1+ / Windows 11</strong></p>

  <p>
    <a href="https://github.com/Cxluv/FlexASIO-RS/releases/tag/FlexASIO-RS">
      <img src="https://img.shields.io/github/v/release/Cxluv/FlexASIO-RS?label=Download&color=0078D6&logo=windows" alt="Release" />
    </a>
    <a href="https://github.com/Cxluv/FlexASIO-RS/actions">
      <img src="https://img.shields.io/github/actions/workflow/status/Cxluv/FlexASIO-RS/release.yml?label=Build&logo=github" alt="Build Status" />
    </a>
    <img src="https://img.shields.io/badge/Rust-2021-orange?logo=rust" alt="Rust" />
    <img src="https://img.shields.io/badge/Windows-10%2021H1%2B%20%7C%2011%20(x64)-2ea44f" alt="Windows x64" />
    <a href="LICENSE">
      <img src="https://img.shields.io/badge/License-MIT-blue" alt="MIT License" />
    </a>
  </p>

  <p>
    <a href="#tải-xuống--cài-đặt">Tải xuống</a> •
    <a href="#tính-năng-chính">Tính năng</a> •
    <a href="#kiến-trúc-dự-án">Kiến trúc</a> •
    <a href="#cấu-hình">Cấu hình</a> •
    <a href="#tự-biên-dịch-từ-mã-nguồn">Tự biên dịch</a>
  </p>
</div>

---

## Tải xuống & Cài đặt

1. Tải tệp **`FlexASIO-RS-Setup.exe`** tại trang [**Releases**](https://github.com/Cxluv/FlexASIO-RS/releases/tag/FlexASIO-RS).
2. Chạy tệp cài đặt (tự động yêu cầu quyền Administrator và kiểm tra Windows 10 Build 19043+).
3. Mở DAW (**Ableton Live**, **FL Studio 64-bit**, **REAPER**, **Cubase**...) → **Audio Settings** → chọn Driver Type là **ASIO** → chọn **`FlexASIO-RS`**.

> Bộ cài đã tích hợp sẵn cả Driver và giao diện **FlexASIO GUI**, hỗ trợ gỡ sạch hoàn toàn trong **Windows Settings → Apps**.

---

## Tính năng chính

- **Thuần Rust, không phụ thuộc ngoài**: Giao tiếp trực tiếp với Windows WASAPI qua `cpal`, không cần PortAudio hay CMake.
- **Cài song song không xung đột**: Dùng CLSID riêng (`{D8C7A421-9E3B-4F7A-9B61-2C8E4F10A53B}`), hoạt động độc lập với FlexASIO bản gốc.
- **Mở GUI ngay từ DAW**: Bấm *Hardware Setup / Show ASIO Panel* trong DAW để mở **FlexASIO GUI** (tự động đưa cửa sổ đang chạy lên trước, không mở trùng).
- **Tự động nạp lại cấu hình**: Driver theo dõi `%USERPROFILE%\FlexASIO.toml` và gửi `kAsioResetRequest` để DAW cập nhật ngay khi bạn bấm **Lưu** hoặc bật **Auto**.
- **Hỗ trợ WASAPI Loopback**: Thu âm trực tiếp tín hiệu từ thiết bị phát hệ thống qua mục `[Loopback]` trong GUI.

---

## Kiến trúc dự án

| Crate | Đầu ra | Chức năng |
| :--- | :--- | :--- |
| `crates/driver` | `flexasio_rs.dll` | ASIO COM Driver 64-bit kết nối WASAPI và theo dõi cấu hình |
| `crates/gui` | `FlexASIOGUI.exe` | Giao diện điều khiển trực quan (`egui/eframe`) chỉnh thiết bị & độ trễ |
| `crates/setup` | `FlexASIO-RS-Setup.exe` | Bộ cài đặt độc lập nhúng sẵn DLL + GUI, tự đăng ký COM & Registry |

<details>
<summary><strong>Xem cây thư mục chi tiết</strong></summary>

```text
FlexASIO-RS/
├── .github/
│   ├── ISSUE_TEMPLATE/bug_report.md
│   └── workflows/release.yml
├── crates/
│   ├── driver/          # ASIO COM DLL (flexasio_rs.dll)
│   ├── gui/             # Giao diện điều khiển egui (FlexASIOGUI.exe)
│   └── setup/           # Bộ cài đặt 1 file .exe (FlexASIO-RS-Setup.exe)
├── BUILD_EXE.bat        # Build & đóng gói 1 click trên Windows
├── build_exe.ps1        # Script tự kiểm tra Rust/MSVC và đóng gói
├── Cargo.toml
├── CONTRIBUTING.md
├── LICENSE
└── README.md
```

</details>

---

## Cấu hình

Tệp cấu hình được lưu tại `%USERPROFILE%\FlexASIO.toml` (có thể chỉnh trực tiếp bằng **FlexASIO GUI**):

```toml
backend = "Windows WASAPI"
bufferSizeSamples = 256

[input]
# Đặt device = "" để tắt đầu vào, hoặc chọn thiết bị trong FlexASIO GUI

[output]
# Để trống để sử dụng thiết bị phát mặc định của Windows
```

---

## Tự biên dịch từ mã nguồn

**Yêu cầu:** Windows 10 21H1+ (x64), [Rust (`x86_64-pc-windows-msvc`)](https://rustup.rs/) và [Visual Studio Build Tools](https://visualstudio.microsoft.com/visual-cpp-build-tools/) (*Desktop development with C++*).

Chạy tệp **`BUILD_EXE.bat`** để tự động biên dịch và xuất bộ cài ra thư mục `dist\FlexASIO-RS-Setup.exe`.

<details>
<summary><strong>Biên dịch thủ công bằng Cargo</strong></summary>

```powershell
cargo build --release -p flexasio_rs
cargo build --release -p flexasio-gui
cargo build --release -p flexasio_setup
```

</details>

---

## Bản quyền & Ghi công

- Phát hành theo giấy phép [**MIT License**](LICENSE) — tác giả `chowbathong`.
- Lấy cảm hứng từ [FlexASIO](https://github.com/dechamps/FlexASIO) của Etienne Dechamps.
- *ASIO is a trademark and software of Steinberg Media Technologies GmbH.*
