# rok-linux

Chạy **Rise of Kingdoms bản PC** trên Linux bằng Proton Experimental, không cần thêm game vào Steam.

[English](README.md)

> Dự án cá nhân, không liên quan tới Lilith Games. Kho này **không chứa file game**: bạn tự tải bộ cài từ trang chính thức.

> [!WARNING]
> **Tài khoản có thể bị khóa nhầm.** Game có phần chống gian lận của NetEase (`NEP2.dll`), không rõ nó đánh giá Proton thế nào.
> Chưa thấy ca nào của Rise of Kingdoms, nhưng NetEase từng [khóa nhầm rồi gỡ](https://www.gamingonlinux.com/2025/01/marvel-rivals-team-issue-a-statement-on-recent-bans-for-steam-deck-and-macos-players/page=1/) người chơi Marvel Rivals trên Linux.
> Nên hỏi nhà phát hành trước, và đừng dùng tài khoản bạn không muốn mất. Bạn tự chịu trách nhiệm.
>
> Script không sửa file game, không tự động chơi và không che giấu Proton khỏi phần chống gian lận. Kho này không nhận đóng góp làm những việc đó.

## Cần có

- Steam (bản cài thường, không phải Flatpak) và một driver Vulkan chạy được
- Proton Experimental: `steam steam://install/1493710`
- Steam Linux Runtime mà Proton đó yêu cầu, hiện là 4.0: `steam steam://install/4183110` (`rok doctor` sẽ báo đúng bản)

## Cài và chơi

```bash
git clone https://github.com/JunCodera1/rok-linux.git
cd rok-linux
./rok doctor                     # xem còn thiếu gì
./rok install ~/Downloads/ten-bo-cai.exe
./build-codecs.sh                # tùy chọn: để hiện video mở đầu, cần curl, gcc và make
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
| Video mở đầu đen hoặc sọc màu | Cần cả hai: đúng Steam Linux Runtime (xem `rok doctor`) và bộ giải mã H.264 (`./build-codecs.sh`), vì bộ Steam cho Proton mượn không bật H.264 |
| Tắt game thì cửa sổ đứng hình | Lỗi của Wine: `wineserver` sập lúc game đóng. `rok run` tự dọn sau khoảng 2 giây; nếu còn kẹt thì `rok stop` |

## Đã thử trên

Arch Linux, NVIDIA RTX 2050, Proton Experimental, KDE Plasma và Hyprland. Máy khác chưa thử.

## Kiểm tra

`tests/run.sh`

## Giấy phép

[MIT](LICENSE). Chỉ áp dụng cho script trong kho này, không áp dụng cho game.
