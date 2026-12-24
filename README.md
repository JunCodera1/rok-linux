# rok-linux

Chạy **Rise of Kingdoms bản PC** trên Linux bằng Proton Experimental, không cần thêm game vào Steam.
*Run the PC version of Rise of Kingdoms on Linux with Proton Experimental. [English below](#english).*

> Dự án cá nhân, không liên quan tới Lilith Games. Kho này **không chứa file game**: bạn tự tải bộ cài từ trang chính thức.
> Nhà phát hành không hỗ trợ chính thức Linux, bạn tự chịu trách nhiệm với tài khoản của mình.

## Cần có

- Steam (bản cài thường, không phải Flatpak) và một driver Vulkan chạy được
- Proton Experimental: `steam steam://install/1493710`
- Steam Linux Runtime 3.0 (sniper): `steam steam://install/1628350`

## Cài và chơi

```bash
git clone https://github.com/JunCodera1/rok-linux.git
cd rok-linux
./rok doctor                     # xem còn thiếu gì
./rok install ~/Downloads/ten-bo-cai.exe
./rok run
./rok shortcut                   # thêm vào menu ứng dụng
```

Khi cài, giữ nguyên thư mục mặc định. Đã có sẵn thư mục game thì dùng `./rok link "/đường/dẫn/Rise of Kingdoms"` thay cho `install`.

| Lệnh | Tác dụng |
|---|---|
| `rok run` | Mở game, tự dọn nếu lần trước game bị sập |
| `rok stop` | Đóng game và mọi thứ nó mở, không đụng game Wine khác |
| `rok doctor` | Kiểm tra Steam, Proton, runtime, Vulkan và game |
| `rok shortcut [remove]` | Thêm / gỡ mục trong menu |

Đổi thư mục hay con trỏ chuột: xem [config.example](config.example).

## Lỗi thường gặp

| Hiện tượng | Nguyên nhân và cách xử lý |
|---|---|
| Trang điều khoản / đăng nhập đen hoặc trắng, kẹt ở 6% | Cần `WINE_DISABLE_FULLSCREEN_HACK=1`, script đã đặt sẵn |
| Video mở đầu chỉ có sọc màu | Gặp ở Proton 10. Dùng Proton Experimental |
| Cửa sổ đứng hình sau khi game sập | `rok stop` rồi `rok run` |
| Game sập khi kéo giãn cửa sổ | Nghi ngờ, chưa chắc chắn. Nên đổi kích thước trong game |

## Đã thử trên

Arch Linux, NVIDIA RTX 2050, Proton Experimental, KDE Plasma và Hyprland. Máy khác chưa thử.

## English

Needs Steam (native package), Proton Experimental, Steam Linux Runtime 3.0 (sniper) and a working Vulkan driver.
Get the installer from the official site; no game files are included here.

```bash
./rok doctor
./rok install ~/Downloads/setup.exe    # or: ./rok link "/path/to/Rise of Kingdoms"
./rok run
./rok shortcut
```

Two things make it work: Proton **Experimental** (Proton 10 shows colour bars instead of the intro video) and
`WINE_DISABLE_FULLSCREEN_HACK=1` (otherwise the terms and sign-in pages stay blank and loading stops at 6%).
Tested on one machine only: Arch Linux, RTX 2050. Not affiliated with Lilith Games.

Tests: `tests/run.sh`

## Giấy phép / License

[MIT](LICENSE). Chỉ áp dụng cho script trong kho này, không áp dụng cho game. / Covers the scripts here, not the game.
