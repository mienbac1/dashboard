# Training MB1 Dashboard

Dashboard quản lý đào tạo MB1: Tổng quan, Tiến độ KPI, Xây kênh TikTok, Cài đặt.
Trang tĩnh (GitHub Pages) + dữ liệu và đăng nhập trên Supabase.

## Cài đặt
1. Supabase: tạo project, vào **SQL Editor** chạy `schema.sql` (bắt buộc), `seed.sql` (dữ liệu mẫu, tuỳ chọn).
2. Supabase > **Authentication > Sign In / Providers > Email**: tắt **Confirm email**.
3. Điền `url` và `anonKey` (Project Settings > API) vào `config.js`.
4. GitHub: Settings > Pages > Deploy from branch `main` / root.

## Đăng nhập
- Tên đăng nhập = họ tên viết liền không dấu (VD: `tranminhduc`), mật khẩu mặc định `123456`.
- Nếu chưa chạy `seed.sql`: người đăng nhập đầu tiên tự trở thành Leader.
- Chỉ người có tên trong danh sách User Trainer mới đọc được dữ liệu (RLS).

## Chạy local trên máy (không cần Supabase)
- Mở thẳng file `index.html` (bấm đúp) hoặc chạy bằng Live Server (localhost): dashboard tự chuyển sang **chế độ LOCAL**, dữ liệu lưu trong trình duyệt của máy, có sẵn dữ liệu mẫu.
- Đăng nhập: `nguyentuanlinh` / `123456`.
- Xoá dữ liệu local: F12 > Application > Local Storage > xoá các khoá `mb1-local-*`.
- Bản trên GitHub Pages (https) vẫn dùng Supabase như cũ.
