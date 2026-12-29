# Hướng dẫn Deploy Holyy Miễn Phí 100% (Cách 1: Neon + Render + Vercel/Cloudflare Pages)

Tài liệu này hướng dẫn từng bước đưa **Holyy** lên mạng miễn phí hoàn toàn mà **không cần thẻ ngân hàng** (0đ).

---

## Kiến trúc Deploy Miễn phí

1. **Database (PostgreSQL 16):** **Neon.tech** (Free 500 MB vĩnh viễn, không bị xóa sau 30 ngày)
2. **Backend (Spring Boot Java 21 Docker):** **Render.com** (Free 512 MB RAM, tự động dùng `render.yaml` & `backend/Dockerfile` đã tối ưu RAM)
3. **Frontend (Vue 3 Vite):** **Vercel** hoặc **Cloudflare Pages** (Free CDN toàn cầu, tự động rewrite SPA)

---

## Bước 1: Đẩy code lên GitHub (Private hoặc Public)

Kiểm tra `.gitignore` để **KHÔNG** đẩy nhầm file `.env`, key API thật hay thư mục `uploads/` lên GitHub, sau đó commit & push toàn bộ repo `hanzi-master` lên GitHub.

---

## Bước 2: Tạo Database PostgreSQL miễn phí trên Neon.tech

1. Đăng ký tài khoản miễn phí tại `https://neon.tech` (đăng nhập bằng GitHub cho nhanh).
2. Tạo Project mới tên `holyy-db`, chọn Region gần Việt Nam nhất (**AWS Asia Pacific · Singapore `ap-southeast-1`**).
3. Vào mục **Connection Details**, chọn kiểu **Java / JDBC** (hoặc copy chuỗi PostgreSQL rồi tách thông số):
   - Bạn cần ghi lại 3 giá trị:
     - `DATABASE_JDBC_URL`: dạng `jdbc:postgresql://<host>-pooler.ap-southeast-1.aws.neon.tech:5432/neondb?sslmode=require`
     - `POSTGRES_USER`: ví dụ `neondb_owner`
     - `POSTGRES_PASSWORD`: mật khẩu Neon cấp sẵn
4. Khi Backend khởi động lần đầu tiên, **Flyway** sẽ tự động chạy toàn bộ migration `V1` → `V14` để tạo bảng và nạp đủ từ vựng HSK 1 & HSK 2 vào Neon!

---

## Bước 3: Deploy Backend lên Render.com (Free)

1. Đăng ký tài khoản tại `https://render.com` bằng GitHub.
2. Chọn **New + → Blueprint** (hoặc **New + → Web Service** kết nối repo GitHub — chọn cấu hình từ `render.yaml` ở thư mục gốc).
3. Nếu dùng Blueprint từ `render.yaml`, Render sẽ tự cấu hình:
   - Runtime: `Docker` (`./backend/Dockerfile`, đã tối ưu `-Xmx280m -XX:+UseSerialGC` cho gói 512 MB RAM).
   - Region: `Singapore`.
   - Health Check: `/api/v1/health`.
4. Điền các biến môi trường (Environment Variables) trên Render:
   - `DATABASE_JDBC_URL`: chuỗi JDBC từ Bước 2
   - `POSTGRES_USER`: username Neon
   - `POSTGRES_PASSWORD`: password Neon
   - `JWT_SECRET`: bấm Generate trên Render hoặc nhập chuỗi ngẫu nhiên dài >= 64 ký tự
   - `ADMIN_EMAIL`: email Google của quản trị viên (ví dụ `admin@yourdomain.com`)
   - `GEMINI_API_KEY`: API key Google AI Studio của bạn
   - `GOOGLE_CLIENT_ID`: Client ID đăng nhập Google (bắt buộc)
   - `CORS_ALLOWED_ORIGINS`: tạm điền `http://localhost:5173`, **sau khi xong Bước 4 sẽ quay lại sửa thành URL Vercel/Cloudflare Pages thật** (ví dụ `https://holyy.vercel.app`)
5. Bấm Deploy và chờ ~3–5 phút cho tới khi status chuyển sang **Live**. Ghi lại URL backend, ví dụ: `https://holyy-backend.onrender.com`.
6. Kiểm tra nhanh bằng cách mở trình duyệt vào `https://holyy-backend.onrender.com/api/v1/health` — thấy JSON `"success": true` là Backend đã chạy ngon!

---

## Bước 4: Deploy Frontend lên Vercel (hoặc Cloudflare Pages)

### Lựa chọn A: Vercel (khuyên dùng, cực nhanh)
1. Vào `https://vercel.com` → **Add New → Project** → chọn repo GitHub `hanzi-master`.
2. Cấu hình Build:
   - **Root Directory:** `frontend`
   - **Framework Preset:** `Vite`
   - **Build Command:** `npm run build`
   - **Output Directory:** `dist`
3. Thêm Environment Variable:
   - `VITE_API_BASE_URL` = `https://holyy-backend.onrender.com` *(không có dấu `/` ở cuối)*
4. Bấm **Deploy**. Bạn sẽ nhận được URL miễn phí dạng `https://holyy-web.vercel.app`.
   *(File `frontend/vercel.json` đã cấu hình sẵn để F5 ở mọi trang con không bị lỗi 404).*

### Lựa chọn B: Cloudflare Pages
1. Vào **Cloudflare Dashboard → Workers & Pages → Create → Pages → Connect to Git**.
2. Cấu hình **Root directory:** `frontend`, **Build command:** `npm run build`, **Build output directory:** `dist`.
3. Thêm biến môi trường `VITE_API_BASE_URL=https://holyy-backend.onrender.com` rồi Deploy.
   Cloudflare Pages tự trả về `index.html` cho đường dẫn của Vue Router khi thư mục gốc không có `404.html`. Với Cloudflare Workers, `frontend/wrangler.jsonc` đã bật `single-page-application`. Không thêm quy tắc `/* /index.html 200` vào `_redirects` vì Workers sẽ báo lỗi vòng lặp.

---

## Bước 5: Nối CORS & Google OAuth Login (Quan trọng!)

1. Quay lại **Render Dashboard → Environment** của `holyy-backend`:
   - Sửa `CORS_ALLOWED_ORIGINS` thành URL Frontend thật vừa nhận ở Bước 4, ví dụ:
     `https://holyy-web.vercel.app`
     *(Nếu dùng cả preview domain của Vercel, có thể thêm `CORS_ALLOWED_ORIGIN_PATTERNS=https://*.vercel.app`)*.
   - Nếu tài khoản Admin đã seed thành công, bạn có thể đổi `ADMIN_SEED_ENABLED=false`.
2. Cấu hình **Đăng nhập bằng Google** (bắt buộc)
   - Vào **Google Cloud Console → APIs & Services → Credentials → OAuth 2.0 Client ID**.
   - Trong mục **Authorized JavaScript origins**, thêm `https://holyy-web.vercel.app`.

---

## Mẹo giữ Backend Render luôn thức nhanh (Tùy chọn)

Gói Render Free sẽ ngủ sau **15 phút** không có request (lần đầu mở lại mất ~30–45 giây). Để giữ web phản hồi nhanh trong giờ học buổi tối/ban ngày:
- Tạo tài khoản miễn phí tại `https://uptimerobot.com`.
- Tạo 1 HTTP Monitor ping `https://holyy-backend.onrender.com/api/v1/health` mỗi **10 phút**.
