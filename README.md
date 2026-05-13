# XUnity.AutoTranslator – Bộ Cài Đặt Tự Động

Công cụ tự động cài đặt [XUnity.AutoTranslator](https://github.com/bbepis/XUnity.AutoTranslator) vào các game Unity, hỗ trợ **Mono (x86/x64)** và **IL2CPP (x86/x64)**. Dịch tự động sang **Tiếng Việt** (hoặc bất kỳ ngôn ngữ nào).

---

## Tính năng

- ✅ Tự động phát hiện kiến trúc game: **32-bit (x86)** hay **64-bit (x64)**
- ✅ Tự động phát hiện loại runtime: **Mono** hay **IL2CPP**
- ✅ Hỗ trợ nhập đường dẫn **thư mục** hoặc kéo thả **file .exe**
- ✅ Tự động cài đúng phiên bản BepInEx tương ứng
- ✅ Hỗ trợ `FromLanguage=auto` (game nhiều ngôn ngữ)

---

## Yêu cầu

Trước khi dùng, bạn cần tự tải về và đặt vào thư mục này:

### 1. BepInEx Mono x64 (cho game Mono 64-bit)
- Tải: [BepInEx Releases](https://github.com/BepInEx/BepInEx/releases)
- File: `BepInEx_win_x64_5.x.x.zip`
- Giải nén vào thư mục `BepInEx/`

### 2. BepInEx Mono x86 (cho game Mono 32-bit)
- Tải: [BepInEx Releases](https://github.com/BepInEx/BepInEx/releases)
- File: `BepInEx_win_x86_5.x.x.zip`
- Giải nén vào thư mục `BepInEx_win_x86_5.x.x/`

### 3. BepInEx IL2CPP x64 (cho game IL2CPP 64-bit)
- Tải: [BepInEx Releases](https://github.com/BepInEx/BepInEx/releases)
- File: `BepInEx-Unity.IL2CPP-win-x64-6.x.x.zip`
- Giải nén vào thư mục `BepInEx-Unity.IL2CPP-win-x64-6.x.x/`

### 4. BepInEx IL2CPP x86 (cho game IL2CPP 32-bit)
- Tải: [BepInEx Releases](https://github.com/BepInEx/BepInEx/releases)
- File: `BepInEx-Unity.IL2CPP-win-x86-6.x.x.zip`
- Giải nén vào thư mục `BepInEx-Unity.IL2CPP-win-x86-6.x.x/`

### 5. XUnity.AutoTranslator (plugin dịch)
- Tải: [XUnity Releases](https://github.com/bbepis/XUnity.AutoTranslator/releases)
- File: `XUnity.AutoTranslator-BepInEx-5.x.x.zip`
- Giải nén, copy thư mục `BepInEx/plugins/` vào `BepInEx/plugins/` của project này

---

## Cấu trúc thư mục

```
translation/
├── INSTALL.bat                              ← Nhấp đúp để chạy
├── install_translator.ps1                   ← Script chính
├── doorstop_config.ini                      ← Config doorstop (Mono)
├── winhttp.dll                              ← Hook DLL (Mono x64)
│
├── BepInEx/                                 ← BepInEx Mono x64
│   ├── config/
│   │   └── AutoTranslatorConfig.ini         ← Cấu hình bộ dịch
│   ├── plugins/
│   │   ├── XUnity.AutoTranslator/
│   │   └── XUnity.ResourceRedirector/
│   └── core/ (tải về, không commit)
│
├── BepInEx_win_x86_5.x.x/                  ← BepInEx Mono x86
├── BepInEx-Unity.IL2CPP-win-x64-6.x.x/    ← BepInEx IL2CPP x64
└── BepInEx-Unity.IL2CPP-win-x86-6.x.x/    ← BepInEx IL2CPP x86
```

---

## Cách dùng

1. **Nhấp đúp vào `INSTALL.bat`**
2. Nhập đường dẫn thư mục game (hoặc kéo file `.exe` vào cửa sổ)
3. Chọn ngôn ngữ gốc của game (`en`, `ja`, hoặc `auto`)
4. Script sẽ tự động cài đặt

---

## Phân biệt game Mono và IL2CPP

| Loại | Dấu hiệu nhận biết | BepInEx cần dùng |
|------|-------------------|-----------------|
| **Mono** | Có thư mục `*_Data/Managed/Assembly-CSharp.dll` | BepInEx 5.x |
| **IL2CPP** | Có file `GameAssembly.dll` ở thư mục gốc | BepInEx 6.x |

---

## Cấu hình `AutoTranslatorConfig.ini`

Sau khi cài đặt, tệp config nằm tại:
```
[Game Folder]/BepInEx/config/AutoTranslatorConfig.ini
```

| Thiết lập | Giá trị | Ghi chú |
|-----------|---------|---------|
| `Language` | `vi` | Ngôn ngữ đích (Tiếng Việt) |
| `FromLanguage` | `ja` / `en` / `auto` | Ngôn ngữ gốc của game |
| `EnableBatching` | `False` | Tắt để tránh lỗi |
| `FixRenderedTextSetting` | `1` | Tránh treo game |
| `OverrideFont` | `Arial` | Hiển thị đúng tiếng Việt |

---

## Xử lý sự cố

### Game bị treo sau khi cài
→ Đổi `FixRenderedTextSetting=1` thành `0` trong config

### BepInEx không nạp (`LogOutput.log` không xuất hiện)
→ Kiểm tra architecture: game 32-bit cần `winhttp.dll` x86, game 64-bit cần x64

### Plugin không load (`0 plugins to load` trong log)
→ Với game IL2CPP: đây là lỗi tương thích framework. XUnity v5.6.1 hỗ trợ IL2CPP qua BepInEx 6

### Game IL2CPP: lần đầu chạy lâu
→ BepInEx 6 cần tải IL2CPP runtime từ internet lần đầu (~30 giây). Đóng và mở lại game.

---

## License

Script PowerShell/Batch trong repo này: **MIT License**

Các phần mềm bên thứ 3:
- [BepInEx](https://github.com/BepInEx/BepInEx) — LGPL-2.1
- [XUnity.AutoTranslator](https://github.com/bbepis/XUnity.AutoTranslator) — MIT
