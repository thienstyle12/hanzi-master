# Hanzi Master — Web học tiếng Trung tập trung nhớ mặt chữ (Giáo trình Hán ngữ 3.0)

Ứng dụng học tiếng Trung theo cấu trúc **Giáo trình Hán ngữ 3.0 (Hanyu Jiaocheng)**, tách biệt lớp **Chữ Hán đơn (Hanzi)** và **Từ vựng (Vocabulary)** để giúp người học nhớ sâu mặt chữ, luyện thứ tự nét, ôn tập ngắt quãng FSRS-4.5 (tự động ưu tiên chữ nhiều nét `≥ 9` nét), viết lại cả câu trên web, đọc dịch đoạn văn tổng hợp sau mỗi 3 bài và chấm bài viết tay qua Gemini Vision AI (`gemini-3.5-flash-lite`).

## Kiến trúc & Công nghệ

- **Backend:** Java 21, Spring Boot 3.4 (Modular Monolith + Virtual Threads + Gzip), Spring Data JPA, Spring Security (JWT), Flyway (`V1`–`V5`), PostgreSQL 16.
- **Frontend:** Vue 3, Vite (code-splitting & lazy routes), TypeScript, Pinia, TailwindCSS v4, Hanzi Writer, Cropper.js.
- **AI Grading:** Google Gemini (`gemini-3.5-flash-lite`) với fallback nội bộ khi không cấu hình API key.
- **Dữ liệu chuẩn:** `HANYU_1A` trọn bộ **18 bài** (`8 → 16` từ/bài, tổng `199` từ vựng, `217` chữ Hán), **phủ 100% chuẩn HSK 1** (`151/151` từ), 100% ví dụ và bài tập giới hạn trong phạm vi `Bài 1..N` kèm 6 mốc đọc dịch tổng hợp sau mỗi 3 bài.

## Cấu trúc thư mục

```text
hanzi-master/
├── backend/                   # Spring Boot 3.4 Modular Monolith + Dockerfile
├── frontend/                  # Vue 3 + Vite + Nginx Dockerfile
├── data/                      # File CSV mẫu chuẩn bị import bài học hàng loạt
├── docker-compose.yml         # PostgreSQL 16 cho phát triển cục bộ
├── docker-compose.prod.yml    # Triển khai production (postgres + backend + frontend Nginx)
└── .env.example
```

## Hướng dẫn chạy cục bộ (Dev)

### 1. Khởi động PostgreSQL
```bash
docker compose up -d
```

### 2. Chạy Backend (Spring Boot)
```powershell
cd backend
$env:GEMINI_API_KEY="your-google-ai-studio-key"
mvn spring-boot:run
```
Backend chạy tại `http://localhost:8080`. Flyway tự động áp dụng các migration `V1` → `V7`.

### 3. Chạy Frontend (Vue 3)
```bash
cd frontend
npm install
npm run dev
```
Truy cập `http://localhost:5173`.
- Đăng nhập chỉ bằng Google. Cấu hình `GOOGLE_CLIENT_ID` trên backend và đặt `ADMIN_EMAIL` thành email Google của quản trị viên khi khởi tạo tài khoản quản trị.

## Triển khai Production bằng Docker Compose

1. Tạo file `.env` từ `.env.example` và điền `JWT_SECRET` bảo mật cùng `GEMINI_API_KEY`:
   ```bash
   cp .env.example .env
   ```
2. Build và khởi chạy toàn bộ stack (`postgres` + `backend` + `frontend Nginx`):
   ```bash
   docker compose -f docker-compose.prod.yml up -d --build
   ```
3. Truy cập ứng dụng tại `http://localhost` (hoặc cổng `APP_PORT`).

## Lộ trình phát triển 5 giai đoạn

- [x] **Giai đoạn 0:** Khung Modular Monolith, PostgreSQL + Flyway schema, dữ liệu mẫu Hán ngữ 1, xem lộ trình & chi tiết bài học (ẩn/hiện Pinyin + Hanzi Writer).
- [x] **Giai đoạn 1:** Đăng nhập Google và quản lý phiên bằng JWT, phân quyền `USER`/`ADMIN`, trang Admin CRUD & import hàng loạt bài học/từ vựng từ CSV/Excel (`.xlsx`).
- [x] **Giai đoạn 2:** Flashcard 2 chiều FSRS-4.5 (tự đánh dấu chữ nhiều nét `≥ 9` nét là chữ khó), luyện viết nét Hanzi Writer đồng bộ SRS, phản xạ mặt chữ, chuỗi ngày học (streak) & tiến độ bài học.
- [x] **Giai đoạn 3:** Luyện viết cả câu liền mạch trên bảng canvas (hỗ trợ viết mù + Gemini Vision chấm từng chữ), sắp xếp câu (5 câu/bài), điền từ & dịch câu (6 câu/bài), viết đoạn văn chấm AI và mốc **Đọc dịch đoạn văn tổng hợp sau mỗi 3 bài**.
- [x] **Giai đoạn 4:** Chụp ảnh bài viết tay từ điện thoại (`cropperjs` cắt/xoay/tăng tương phản & nén), cache SHA-256 & quota/ngày, chấm điểm chữ & đoạn văn qua Gemini Vision AI, giao diện Self-Review.
- [x] **Giai đoạn 5:** Dashboard thống kê FSRS & danh sách chữ hay quên / nhiều nét (`/dashboard`), tối ưu nén Gzip + chia nhỏ bundle frontend, kiểm thử đầy đủ & đóng gói Docker production (`docker-compose.prod.yml`).
