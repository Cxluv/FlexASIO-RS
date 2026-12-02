# Đóng góp cho FlexASIO-RS

Chào mừng mọi đóng góp, báo lỗi và đề xuất tính năng mới!

## Quy trình đề xuất thay đổi (Pull Request)

1. Fork repository này và tạo nhánh mới từ `main`:
   ```bash
   git checkout -b feat/ten-tinh-nang
   ```
2. Đảm bảo biên dịch thành công đủ 3 crate trên Windows 64-bit (`x86_64-pc-windows-msvc`):
   ```powershell
   cargo build --release -p flexasio_rs
   cargo build --release -p flexasio-gui
   cargo build --release -p flexasio_setup
   ```
3. Format mã nguồn chuẩn Rust trước khi commit:
   ```powershell
   cargo fmt --all
   ```
4. Tạo Pull Request mô tả rõ thay đổi và kết quả kiểm thử trên DAW (Ableton Live, FL Studio, REAPER...).

## Báo lỗi

Khi mở Issue, vui lòng đính kèm:
- Phiên bản Windows (ví dụ: Windows 10 21H2 Build 19044 hoặc Windows 11 23H2).
- Tên DAW & phiên bản (64-bit).
- Nội dung tệp `%USERPROFILE%\FlexASIO.toml` và thiết bị âm thanh đang sử dụng.
