# Holyy 🦊 — Kế hoạch phát triển tính năng Online (người học tương tác với nhau)

> Phiên bản: 1.0 · Cập nhật: 2026-12-16
> Phạm vi: xây thêm lớp "xã hội / thời gian thực" **trên nền các tính năng đã có**, không viết lại hệ thống hiện tại.

---

## 1. Hiện trạng làm nền tảng

| Nhóm | Đã có | Dùng lại cho online |
|---|---|---|
| Tài khoản | Đăng ký/đăng nhập, Google Login, JWT, `User` (displayName, avatarUrl, role) | Hồ sơ công khai, bạn bè |
| Học tập | HSK1/2/3 (30 bài/cấp), flashcard FSRS, viết tay, luyện câu, đọc dịch đoạn, thi thử, kiểm tra trình độ | Thách đấu, bảng xếp hạng, học nhóm |
| Kinh tế | Xu, mồi câu, nhiệm vụ ngày, điểm danh tuần, vòng quay (free 1 lần/ngày, thêm 30 Xu), mở khóa bài bằng Xu | Quà tặng, cược Xu, phần thưởng sự kiện |
| Minigame | Câu cá (3 hồ, 72 loài cá), Bắn cung số đếm (trần 100 Xu/ngày) | PvP, giải đấu, trao đổi cá |
| Hạ tầng | Spring Boot 3 + PostgreSQL + Flyway (đã tới V17), rate limit theo IP, Vue 3 + Pinia, deploy free (Vercel/Render) | Thêm bảng mới `V18+`, WebSocket/SSE |

**Ràng buộc quan trọng**
- Deploy bản free: backend có thể "ngủ", RAM nhỏ → ưu tiên **polling nhẹ / SSE**, chỉ dùng WebSocket ở chỗ thật sự cần real-time.
- Không được sửa migration `V1–V17`; mọi thay đổi DB là file mới (`V18__...`).
- Người học thường ở nơi công cộng → **mọi tính năng online đều phải chơi được không cần nói/mic**.
- Chống gian lận Xu: server là nguồn sự thật, client chỉ gửi hành động.

---

## 2. Nguyên tắc thiết kế

1. **Tăng tốc độ học, không phải gây xao nhãng**: mọi tương tác xã hội gắn với từ vựng/ngữ pháp đã học.
2. **Công bằng theo trình độ**: ghép cặp/bảng xếp hạng chia theo HSK, nội dung chỉ lấy từ cấp độ người chơi đã mở.
3. **An toàn trước hết**: người dùng phổ thông, có thể là học sinh → không chat tự do mặc định, có báo cáo/chặn.
4. **Xu có kiểm soát**: có trần thu nhập/ngày cho mỗi nguồn mới để không phá cân bằng kinh tế hiện tại.
5. **Làm nhỏ, ra sớm, đo lường**: mỗi giai đoạn tự đứng được, có thể tắt bằng feature flag.

---

## 3. Danh sách tính năng (ưu tiên theo giá trị / chi phí)

### Giai đoạn 1 — Nền tảng xã hội (nhẹ, không cần real-time)

#### 1.1 Hồ sơ công khai & Bạn bè
- Trang hồ sơ: avatar, tên, cấp HSK, chuỗi ngày học, số từ đã thuộc, huy hiệu, bộ sưu tập cá (x/72).
- Kết bạn bằng **mã bạn bè (friend code 8 ký tự)** hoặc tìm theo tên hiển thị; chấp nhận/từ chối lời mời.
- Quyền riêng tư: công khai / chỉ bạn bè / ẩn.
- **DB:** `friendships(user_id, friend_id, status, created_at)`, `user_profiles(user_id, friend_code, privacy, bio)`.
- **API:** `GET /api/v1/social/profile/{id}`, `POST /social/friends/request`, `POST /social/friends/{id}/accept`, `GET /social/friends`.

#### 1.2 Bảng xếp hạng (Leaderboard)
- Tuần / Tháng / Toàn thời gian, chia theo cấp HSK. Các bảng:
  - 📚 Chăm học (số từ ôn đúng / điểm FSRS trong tuần)
  - 🔥 Chuỗi ngày học dài nhất
  - 🏹 Bắn cung (số lần trúng liên tiếp cao nhất — **điểm, không phải Xu**)
  - 🎣 Câu cá (độ hiếm cao nhất, số loài đã sưu tầm)
- Chỉ xếp hạng bạn bè hoặc toàn hệ thống (người dùng chọn).
- **DB:** bảng tổng hợp `weekly_scores(user_id, week_start, metric, value)` cập nhật khi có sự kiện học; **không** tính realtime bằng `COUNT` nặng.
- **Phần thưởng:** top 3 cuối tuần nhận Xu + huy hiệu (cộng một lần, có trần).

#### 1.3 Huy hiệu & Thành tựu
- "Học 7 ngày liên tiếp", "Hoàn thành HSK1", "Bắt được cá Bí ẩn", "Quay trúng 100 Xu"...
- Hiển thị trên hồ sơ, là cơ sở khoe với bạn bè.
- **DB:** `badges`, `user_badges(user_id, badge_code, earned_at)`.

#### 1.4 Hoạt động bạn bè (Feed gọn)
- Dòng sự kiện: "A vừa hoàn thành Bài 12 HSK2", "B bắt được 🐉 cá Bí ẩn".
- Có nút 👏 / 🔥 phản ứng (không bình luận tự do ở giai đoạn này).
- **DB:** `activity_events(id, user_id, type, payload_json, created_at)`; chỉ ghi các sự kiện đáng chú ý.

---

### Giai đoạn 2 — Thi đua bất đồng bộ (async, chưa cần real-time)

#### 2.1 Thách đấu từ vựng 1-vs-1 (Async Duel)
- Gửi lời thách đấu cho bạn: cùng bộ **10 câu** (chọn nghĩa / điền từ / sắp xếp câu) lấy từ bài đã học của **cấp thấp hơn trong hai người**.
- Mỗi người làm bất cứ lúc nào trong 24 giờ; hết hạn tự xử lý. Điểm = số đúng + bonus tốc độ.
- Thắng: Xu nhỏ + điểm xếp hạng; thua: không bị trừ Xu (tránh nản).
- **DB:** `duels(id, challenger_id, opponent_id, hsk_level, question_seed, status, expires_at)`, `duel_results(duel_id, user_id, score, time_ms)`.
- **Chống gian lận:** server sinh đề bằng `seed`, chấm điểm phía server, ghi nhận thời gian từ lúc nhận đề.

#### 2.2 Nhiệm vụ chung của bạn bè (Co-op Quest)
- Nhiệm vụ tuần theo nhóm 2–4 bạn: "Cả nhóm ôn đủ 200 thẻ trong tuần".
- Hoàn thành → mọi thành viên nhận thưởng; thúc đẩy nhắc nhau học.
- **DB:** `team_quests`, `team_quest_members`, `team_quest_progress`.

#### 2.3 Tặng quà / Trao đổi
- Tặng **mồi câu** hoặc **cá đã bắt** cho bạn (giới hạn số lượng/ngày, phí hệ thống nhỏ để chống farm Xu giữa 2 tài khoản).
- Trao đổi cá hiếm giữa bạn bè (cả hai xác nhận mới thực hiện).
- **DB:** `gift_transactions`, `trade_offers`; ghi `coin_transactions` để audit.

---

### Giai đoạn 3 — Real-time nhẹ (SSE/WebSocket)

#### 3.1 Phòng học nhóm (Study Room)
- Tạo phòng có mã mời, tối đa 6 người, **chế độ ôn cùng giờ** (Pomodoro 25 phút): thấy ai đang học, số thẻ mỗi người đã ôn (không xem được nội dung riêng).
- Có thể bật "nhạc chill" chung (đã có nhạc câu cá → tách thành module dùng lại).
- **Công nghệ:** SSE cho trạng thái phòng (một chiều, rẻ trên gói free); gửi hành động bằng REST.

#### 3.2 Đấu trực tiếp (Live Duel / Quiz Arena)
- Ghép nhanh 2 người cùng cấp HSK, 10 câu, hiển thị điểm đối thủ thời gian thực.
- Bản mở rộng "Arena" 4–8 người kiểu Kahoot do chủ phòng tạo (dùng bài đã chọn).
- **Công nghệ:** WebSocket (STOMP trên Spring) hoặc SSE + REST; trạng thái trận giữ trong bộ nhớ, ghi kết quả cuối vào DB.
- **Ghép cặp:** hàng đợi theo `hsk_level`, timeout 20s thì chuyển sang đấu với "Holyy Bot" để không bắt chờ.

#### 3.3 Minigame PvP
- 🏹 **Bắn cung đối kháng:** cả hai nghe cùng một số tiếng Trung, ai bắn đúng bia **nhanh hơn** thắng vòng; best-of-5.
- 🎣 **Cuộc thi câu cá 5 phút:** cùng hồ, ai tổng giá trị cá cao nhất thắng (mồi do hệ thống cấp, không dùng mồi cá nhân để công bằng).
- Thưởng Xu có trần/ngày, tách riêng khỏi trần bắn cung 100 Xu hiện tại.

---

### Giai đoạn 4 — Cộng đồng & Nội dung do người dùng tạo

#### 4.1 Hỏi đáp theo bài (Q&A)
- Mỗi bài học có mục "Hỏi đáp": đặt câu hỏi, trả lời, bình chọn hữu ích; câu trả lời hay được ghim.
- AI (Gemini đã tích hợp) gợi ý trả lời nháp/tóm tắt để giảm tải cho cộng đồng.
- Kiểm duyệt: báo cáo, ẩn tự động khi bị báo cáo nhiều, admin xem trong trang quản trị sẵn có.

#### 4.2 Bộ thẻ cộng đồng (Shared Decks)
- Người học tạo bộ từ vựng riêng, chia sẻ bằng link/mã; người khác "nhân bản" về FSRS của mình.
- Bộ nổi bật được duyệt vào kho chung.

#### 4.3 Chữa bài viết cho nhau (Peer Review)
- Đăng đoạn văn/câu đã viết; bạn bè sửa lỗi + AI chấm tham khảo (đã có luồng chấm AI).
- Người chữa bài tốt nhận điểm "Cố vấn" và huy hiệu.

#### 4.4 Sự kiện theo mùa
- Giải đấu tuần/tháng, lễ Tết/Trung Thu: cá giới hạn thời gian, nhiệm vụ chủ đề, bảng xếp hạng riêng.

---

## 4. Thiết kế kỹ thuật chung

### 4.1 Kiến trúc
```mermaid
flowchart LR
  FE["Vue 3 + Pinia"] -->|REST| API["Spring Boot API"]
  FE -->|SSE / WebSocket| RT["Realtime Gateway"]
  API --> DB[("PostgreSQL")]
  RT --> MEM["Trạng thái phòng/trận (bộ nhớ)"]
  RT --> DB
  API --> AI["Gemini (chấm/gợi ý)"]
```

- Module backend mới (package theo mẫu hiện có): `social`, `leaderboard`, `duel`, `room`, `community`.
- Mỗi module có `Controller / Service / Repository / Dtos` giống `economy`.
- Realtime: bắt đầu bằng **SSE** (`SseEmitter`), nâng lên WebSocket chỉ khi cần 2 chiều thật sự (Live Duel).

### 4.2 Lộ trình migration (Flyway)
| Migration | Nội dung |
|---|---|
| `V18__social_profiles_friends.sql` | `user_profiles`, `friendships` |
| `V19__leaderboard_badges.sql` | `weekly_scores`, `badges`, `user_badges`, `activity_events` |
| `V20__duels.sql` | `duels`, `duel_results` |
| `V21__team_quests_gifts.sql` | `team_quests*`, `gift_transactions`, `trade_offers` |
| `V22__study_rooms.sql` | `study_rooms`, `room_members` |
| `V23__community_qa_decks.sql` | `lesson_questions`, `lesson_answers`, `shared_decks`, `reports` |

### 4.3 Bảo mật & an toàn
- Rate limit riêng cho nhóm social (kết bạn, gửi quà, tạo thách đấu) trong `RateLimitFilter`.
- Chặn spam lời mời: tối đa N lời mời/ngày; có nút **Chặn / Báo cáo**.
- Lọc từ ngữ + giới hạn độ dài nội dung do người dùng nhập; không cho gửi link/ảnh ở giai đoạn đầu.
- Mọi thao tác liên quan Xu ghi vào `coin_transactions` (đã có) để truy vết.
- Chống farm đa tài khoản: giới hạn quà/trao đổi theo cặp, tài khoản mới có "thời gian chờ" trước khi tặng.
- Quyền riêng tư: không lộ email; chỉ hiện `displayName` + avatar.

### 4.4 Hiệu năng trên gói free
- Bảng xếp hạng: tính định kỳ (scheduler 5–10 phút) rồi cache, không truy vấn tổng mỗi lần mở trang.
- Feed/phản ứng: phân trang con trỏ, tối đa 20 mục/lần.
- Phòng/trận realtime: giới hạn số phòng đồng thời; tự dọn phòng không hoạt động sau 10 phút.
- Frontend dùng polling 15–30s cho thông báo khi chưa bật SSE.

### 4.5 Cân bằng kinh tế
| Nguồn Xu mới | Trần đề xuất |
|---|---|
| Thắng thách đấu async | tối đa 40 Xu/ngày |
| Co-op quest tuần | 50–80 Xu/tuần |
| Top bảng xếp hạng tuần | 30 / 20 / 10 Xu (top 1/2/3) |
| PvP minigame | tối đa 60 Xu/ngày |
| Quà tặng bạn bè | không sinh Xu mới (chỉ chuyển), có phí 10% |

> Tổng Xu kiếm thêm từ online không vượt khoảng **1/2 thu nhập ngày hiện tại** để mở khóa bài vẫn có ý nghĩa.

---

## 5. Giao diện (UI)

- **Mục mới "Cộng đồng"** trong menu ☰: Bạn bè · Bảng xếp hạng · Thách đấu · Phòng học.
- Thẻ **"Thách đấu bạn bè"** đặt dưới 2 minigame ở trang *Nhiệm vụ & Mini Game* (cùng phong cách thumbnail + popup như Vòng quay).
- Hồ sơ công khai dạng thẻ: avatar cáo, cấp HSK, chuỗi ngày, huy hiệu, bộ sưu tập cá.
- Chấm đỏ thông báo cho: lời mời kết bạn, thách đấu mới, quà tặng.
- Giữ nút **"Quay lại"** nhất quán và hỗ trợ giao diện sáng/tối + màn hình điện thoại như các trang hiện tại.

---

## 6. Lộ trình & ước lượng

| Giai đoạn | Nội dung chính | Ước lượng | Ưu tiên |
|---|---|---|---|
| **P1** | Hồ sơ, bạn bè, bảng xếp hạng, huy hiệu, feed gọn | 2–3 tuần | ⭐⭐⭐ |
| **P2** | Thách đấu async, co-op quest, tặng quà/trao đổi | 3–4 tuần | ⭐⭐⭐ |
| **P3** | Phòng học nhóm (SSE), Live Duel, PvP minigame | 4–6 tuần | ⭐⭐ |
| **P4** | Q&A theo bài, bộ thẻ cộng đồng, peer review, sự kiện mùa | 4–6 tuần | ⭐ |

**MVP khuyến nghị (làm trước, ~3 tuần):** Hồ sơ + Bạn bè + Bảng xếp hạng tuần + Thách đấu async. Đây là bộ nhỏ nhất tạo được vòng lặp *"thấy bạn học → muốn thi đua → quay lại học"*.

---

## 7. Chỉ số đo hiệu quả

- **Giữ chân:** D1 / D7 / D30 của người dùng có ≥1 bạn so với người chưa có bạn.
- **Tương tác:** số lời mời kết bạn được chấp nhận, số thách đấu hoàn thành / tạo, số người dùng vào bảng xếp hạng mỗi tuần.
- **Học tập:** số thẻ ôn/ngày của nhóm có bạn bè so với nhóm đối chứng.
- **Kinh tế:** tổng Xu sinh ra từ online/ngày so với trần; tỉ lệ bài được mở khóa.
- **An toàn:** số báo cáo / 1.000 người dùng, thời gian xử lý trung bình.

---

## 8. Rủi ro & cách giảm thiểu

| Rủi ro | Giảm thiểu |
|---|---|
| Lạm dụng Xu bằng nhiều tài khoản | Giới hạn quà theo cặp, phí 10%, thời gian chờ tài khoản mới, trần Xu/ngày |
| Nội dung xấu từ người dùng | Không chat tự do ban đầu, lọc từ, báo cáo/chặn, admin duyệt |
| Backend free "ngủ" làm hỏng real-time | Ưu tiên async, SSE nhẹ, fallback polling, bot thay người khi ghép cặp quá lâu |
| Quá tải DB do bảng xếp hạng | Bảng tổng hợp + scheduler + cache |
| Người mới thấy thua thiệt | Ghép theo HSK, thua không mất Xu, có bảng "Bạn bè" riêng ngoài bảng toàn hệ thống |
| Phình phạm vi | Feature flag từng module, phát hành theo giai đoạn, đo trước khi làm tiếp |

---

## 9. Việc cần quyết định trước khi bắt đầu

1. Có cho phép **chat** (dù hạn chế) hay chỉ "phản ứng nhanh" (emoji/câu mẫu)?
2. Bảng xếp hạng **toàn hệ thống** hay mặc định chỉ **bạn bè**?
3. Giới hạn độ tuổi / cần xác nhận phụ huynh không (nếu có học sinh dưới 16)?
4. Mức trần Xu từ online (mục 4.5) — giữ như đề xuất hay chỉnh?
5. Có nâng cấp hạ tầng (gói trả phí) khi lượng người dùng đồng thời tăng không?

---

## 10. Bước tiếp theo đề xuất

1. Chốt 5 câu hỏi ở mục 9.
2. Viết spec chi tiết + API contract cho **P1** (hồ sơ, bạn bè, bảng xếp hạng).
3. Tạo `V18__social_profiles_friends.sql` và module `social` (backend) + trang *Cộng đồng* (frontend).
4. Bật bằng feature flag cho nhóm thử nghiệm, đo chỉ số mục 7 trong 2 tuần rồi mới sang P2.
