# Holyy · Xem quảng cáo để hồi sinh hoặc nhận xu

**Đề xuất thử trước tính năng hồi 1 tim trong Thám hiểm chơi đơn.** Người chơi có thể cứu một ván đã đi gần hết bản đồ mà không phải mua lại vé. Sau khi kiểm tra được việc trả thưởng, mở thêm nút nhận xu ở khu Mini Game. Chơi đôi triển khai cuối vì hai người có thể thay đổi trạng thái cùng một phòng.

Đây là kế hoạch sản phẩm. Các con số bên dưới là mức thử nghiệm, chưa áp dụng vào game. Holyy chưa xác nhận tài khoản quảng cáo được duyệt, nguồn video có sẵn hay doanh thu thực tế.

## 1. Người chơi nhận được gì?

| Tính năng | Khi nào xuất hiện | Thưởng sau khi đủ điều kiện | Giới hạn đề xuất |
| --- | --- | --- | --- |
| Hồi sinh chơi đơn | Vừa mất tim cuối khi đánh boss và còn đủ năng lượng đánh tiếp | Hồi từ 0 lên 1 tim tại ô đang đứng | 1 lần mỗi ván |
| Hồi sinh chơi đôi | Chính người chơi hết tim, kể cả khi đồng đội còn sống | Chỉ hồi 1 tim cho người xem | 1 lần mỗi người trong một ván |
| Nhận xu | Người dùng chủ động mở mục nhận thưởng ở `/arcade` | +20 xu Holyy | 3 lần mỗi ngày, cách nhau 15 phút |

**Hạn mức theo tài khoản** — Tối đa 2 lần hồi sinh mỗi ngày tính chung hai chế độ và 3 lần nhận xu. Hai hạn mức độc lập, đặt lại lúc 0 giờ Việt Nam. Người đã nhận đủ xu vẫn có quyền hồi sinh. Mỗi quảng cáo chỉ có một phần thưởng được thông báo trước.

**Cân bằng với giá trong game.** Một lượt nhận 20 xu đủ mua 1 mồi thường. Ba lượt được 60 xu, đủ quay thêm 2 lần hoặc mua 1 mồi xịn và còn 10 xu. Nếu chỉ kiếm xu theo cách này, người chơi cần 8 lượt trong ít nhất 3 ngày để mua vé Thám hiểm giá 150 xu. Giữ nguyên xu từ học tập và nhiệm vụ. Không tính việc xem quảng cáo vào 7 nhiệm vụ mở rương.

| Phương án xu | Mức mỗi lần | Trần mỗi ngày | Khi nào cân nhắc |
| --- | --- | --- | --- |
| Thận trọng | 10 × 3 | 30 | Nếu nguồn xu mới làm giảm động lực làm nhiệm vụ |
| **Thử đầu tiên** | **20 × 3** | **60** | Dễ hiểu vì một lần xem tương ứng một mồi thường |
| Ít lần gián đoạn hơn | 30 × 2 | 60 | Nếu người dùng muốn xem ít lần hơn, vẫn giữ cùng trần xu |

## 2. Hồi sinh trong Thám hiểm

### Giao diện lúc mất tim cuối

> **Bạn đã hết tim**  
> Xem 1 video quảng cáo để hồi 1 tim và tiếp tục tại ô này.  
> Còn 1 lần hồi sinh trong ván.  
> **▶ Xem video · +1 ❤️**　 **Kết thúc ván**

Giữ bản đồ phía sau, làm mờ nhẹ và hiển thị số tim còn lại của boss. Hai lựa chọn đều dễ bấm trên điện thoại. Không tự phát video hoặc dùng đồng hồ đếm ngược để ép chọn. Nếu người chơi từ chối, tiếp tục quy tắc kết thúc ván hiện tại.

Sau khi máy chủ xác nhận thưởng và quảng cáo đóng, một trái tim bay từ avatar lên thanh máu. Người chơi trở lại bản đồ, tự bấm đánh tiếp để nhận câu hỏi mới. Không trừ thêm vé, không hoàn năng lượng đã dùng, không hồi máu boss, không phát lại quà đã nhận.

### Thay đổi cần thiết trong game

Hiện tại, `DungeonService.java` đặt trạng thái `LOST` ngay khi người chơi đơn hết tim hoặc cả hai người cùng hết tim. `DungeonView.vue` cũng ngừng lấy cập nhật phòng khi thấy `LOST`. Nếu chỉ thêm nút ở màn hình thua, ván đã kết thúc trước khi người chơi kịp xem.

| Tình huống | Cách xử lý đề xuất |
| --- | --- |
| Chơi đơn, còn quyền hồi sinh | Máy chủ lưu bản đồ sau đòn đánh và chuyển sang `REVIVE_PENDING`. Khóa di chuyển, đánh boss và mở rương trong lúc chờ. |
| Chơi đơn, hết quyền hoặc thiếu năng lượng | Xử thua như hiện tại. Không mời xem nếu không đủ năng lượng đánh lại boss vừa gặp, tối thiểu 5 cho boss nhỏ hoặc 10 cho boss cuối. |
| Một người hết tim trong phòng đôi | Phòng vẫn `IN_PROGRESS`. Người còn sống chơi tiếp. Người hết tim có thể xem hoặc chọn **Cổ vũ đồng đội**. Chỉ khóa thao tác của người hết tim. |
| Cả hai hết tim | Chuyển phòng sang `REVIVE_PENDING` nếu còn người đủ điều kiện. Mỗi người tự chọn. Ngay khi một người hồi sinh, mở lại phòng. Giữ quyền của người còn lại nếu họ đang xem. |
| Tất cả đều từ chối, hết quyền hoặc hết thời gian chờ | Nếu không còn ai sống và không còn lượt đang xác nhận, chuyển `LOST`. Không để một tài khoản mất kết nối giữ phòng vô hạn. |
| Đã thắng, đã thua hẳn hoặc đã rời phòng | Không mở lại phòng, không thay đổi kết quả, không phát lại thưởng boss hoặc rương cuối. |

**Cách tránh mất thưởng khi chơi đôi.** Nếu đồng đội có thể thắng trong lúc người kia xem, nên trao một **lượt hồi 1 tim** được tự động dùng ngay khi ván còn hợp lệ. Nếu phòng đã đóng trước khi xác nhận về, giữ lượt cho lần hết tim đủ điều kiện tiếp theo. Thông báo điều này trước khi xem. Dùng lượt đã giữ trước khi mời xem mới, không cộng dồn quá một lượt dự phòng và vẫn giới hạn một lần hồi mỗi người mỗi ván. Nếu chưa hỗ trợ được tình huống này, chỉ thử chơi đơn.

**Thời gian chờ đề xuất.** Giữ lựa chọn hồi sinh trong 90 giây khi chưa phát quảng cáo. Khi video bắt đầu, thay thời hạn đó bằng thời hạn riêng phù hợp với độ dài quảng cáo và độ trễ xác nhận của nhà cung cấp. Nếu quá hạn chờ đối soát, cho người chơi rời màn hình. Xác nhận hợp lệ đến muộn vẫn phải được xử lý đúng một lần theo quy tắc giữ lượt.

## 3. Nhận xu tại khu Mini Game

Đặt một ô nhỏ cạnh phần thưởng hằng ngày trong `ArcadeHubView.vue`, tách khỏi danh sách nhiệm vụ. Dùng icon đồng xu mặt cáo có sẵn. Không thêm nút quảng cáo vào header, bài học, thẻ FSRS, màn hình thi hoặc giữa lúc đánh boss.

| Trạng thái | Nội dung gợi ý |
| --- | --- |
| Còn lượt | **▶ Xem 1 video quảng cáo · +20 [icon xu]** · Còn 3/3 |
| Đang xác nhận | **Đang xác nhận phần thưởng…** · Khóa nút xem tiếp |
| Đã nhận | Hiện hiệu ứng `showCoinChange(20)` và cập nhật ví từ số dư máy chủ trả về |
| Đang chờ | **Lượt tiếp theo sau 14:59** |
| Hết lượt | **Đã nhận 3/3 hôm nay** · Ẩn nút phát |
| Không có quảng cáo | **Chưa có video phù hợp. Thử lại sau.** · Giữ nguyên số lượt |

Nút xem luôn ghi rõ đây là quảng cáo. Không yêu cầu bấm vào nội dung quảng cáo, mua hàng, tải ứng dụng hoặc truy cập link affiliate. Hai nguồn doanh thu được đo riêng trong [kế hoạch affiliate](AFFILIATE_PLAN.md).

## 4. Chọn giải pháp cho web

| Hướng | Điểm phù hợp | Cần xác nhận trước khi triển khai |
| --- | --- | --- |
| **Google Ad Manager + Google Publisher Tag (GPT)** | Hỗ trợ quảng cáo có thưởng trên web máy tính, điện thoại và máy tính bảng. Có cơ chế xác minh phía máy chủ cho web. [Hướng dẫn Ad Manager](https://support.google.com/admanager/answer/9116812?hl=en) | Kiểm tra quyền sử dụng của tài khoản, nguồn quảng cáo tại Việt Nam, cấu hình chỉ video và khả năng gắn xác nhận với đúng lượt xem. |
| **AdSense H5 Games Ads** | Đáng khảo sát cho màn hình Thám hiểm HTML5. Google có chương trình riêng cho trò chơi và yêu cầu tài khoản AdSense được duyệt. [Điều kiện đăng ký H5 Games Ads](https://support.google.com/adsense/answer/1705831?hl=en) | Xác nhận Holyy được cấp quyền cho trò chơi và vị trí cụ thể. Không mặc định quyền hiển thị trong game áp dụng cho cả trang nhiệm vụ. Kiểm tra cơ chế xác nhận thưởng trước khi dùng cho ví xu. |
| **Video tài trợ trực tiếp** | Có thể làm việc với nhà sách, trung tâm tiếng Trung hoặc đơn vị cung cấp học liệu để chạy một chiến dịch riêng. | Thống nhất quyền sử dụng video, cách đo lượt đủ điều kiện, ngân sách và cách xử lý lượt lỗi. Tách rõ nội dung tài trợ khỏi bài giảng. |

**Điểm quan trọng về định dạng.** Google Ad Manager mặc định có thể phân phối cả video và quảng cáo hiển thị. Nếu muốn đúng yêu cầu “xem video”, chỉ mở thử nghiệm sau khi xác nhận được cấu hình chỉ video. Nếu chấp nhận cả hai định dạng, đổi lời mời thành **Xem quảng cáo** trước khi bật. [Cấu hình quảng cáo có thưởng trên web](https://support.google.com/admanager/answer/9116812?hl=en)

**Quy tắc với quảng cáo Google.** Người chơi chủ động đồng ý từng lần, thấy rõ hành động và phần thưởng trước khi xem, có thể từ chối hoặc đóng. Tim và xu chỉ được dùng trong Holyy bởi tài khoản nhận, không chuyển nhượng, quy đổi ra tiền hoặc dùng mua vật phẩm có thể chuyển cho người khác. Kiểm tra lại nếu sau này thêm giao dịch giữa người chơi. [Chính sách phần thưởng của Google](https://support.google.com/admanager/answer/7496282?hl=en)

Trước khi chạy thật, rà soát đối tượng học sinh, cấu hình nội dung quảng cáo phù hợp độ tuổi, quyền riêng tư và yêu cầu đồng ý theo thị trường. Tắt tính năng với nhóm người dùng chưa xác định được điều kiện phục vụ. Không gửi email, tên thật, bài viết tay, điểm thi hay lịch sử học cho đối tác.

## 5. Xác nhận thưởng và xử lý lỗi

### Một lượt xem từ đầu đến cuối

1. **Kiểm tra điều kiện.** Máy chủ kiểm tra đăng nhập, hạn mức, thời gian chờ, trạng thái ván, vai trò người chơi và số tim. Chỉ mời xem khi thiết bị hỗ trợ định dạng và có quảng cáo sẵn sàng.
2. **Người chơi bấm xem.** Máy chủ tạo mã lượt dùng một lần, giữ chỗ trong hạn mức và lưu chính xác phần thưởng đã hứa. Không nhận số xu hoặc số tim tùy ý từ trình duyệt. Tạm dừng nhạc Holyy, giữ nguyên lựa chọn âm lượng.
3. **Hiển thị quảng cáo.** Với GPT, chờ `rewardedSlotReady` và chỉ hiển thị sau khi người chơi đồng ý. Dùng `rewardedSlotGranted` để cập nhật trạng thái chờ thưởng. Sự kiện đóng hoặc video phát hết không đủ để tự cộng xu. [Các sự kiện chính thức của GPT](https://developers.google.com/publisher-tag/samples/display-rewarded-ad)
4. **Đối chiếu phía máy chủ.** Ưu tiên xác nhận trực tiếp từ nhà cung cấp (SSV). Trong bản thử kỹ thuật, phải chứng minh có thể xác thực thông báo, phân biệt giao dịch và đối chiếu với đúng lượt Holyy. Nếu chưa làm được, chỉ chạy mô phỏng. [Xác minh phía máy chủ cho web](https://support.google.com/admanager/answer/9116812?hl=en)
5. **Trả thưởng đúng một lần.** Trong cùng giao dịch cơ sở dữ liệu, kiểm tra lượt chưa được cấp, khóa bản ghi cần cập nhật, cộng xu hoặc hồi tim, đánh dấu đã trả và chốt hạn mức. Nếu nhận lại cùng xác nhận, trả kết quả cũ. Không cộng lần hai.
6. **Trở về game.** Khi quảng cáo đóng, khôi phục nhạc theo cài đặt trước đó. Tải số dư hoặc trạng thái phòng mới nhất. Nếu còn chờ, cho phép kiểm tra lại sau khi tải lại trang mà không cần xem lại.

### Các trường hợp phải thử

| Trường hợp | Kết quả mong muốn |
| --- | --- |
| Trình chặn quảng cáo, không có nguồn phát, mất mạng trước khi phát | Không mất lượt. Cho thử lại hoặc bỏ qua. Người chơi vẫn có thể kết thúc ván hay cổ vũ đồng đội. |
| Đóng sớm khi chưa đủ điều kiện | Không thưởng, không trừ hạn mức nhận thưởng. Giới hạn số lần yêu cầu lại trong thời gian ngắn. |
| Đóng sau khi đã đủ điều kiện, xác nhận về muộn | Giữ yêu cầu đang chờ và đối soát. Không từ chối chỉ vì màn hình đã đóng. |
| Bấm liên tục, mở hai tab, nhà cung cấp gửi lại xác nhận | Một yêu cầu đang hoạt động mỗi tài khoản, mỗi giao dịch được ghi sổ một lần. |
| Đổi ngày lúc đang xem | Dùng ngày Việt Nam lúc giữ chỗ để tính hạn mức. Không tính cùng lượt cho cả hai ngày. |
| Cả hai cùng hồi sinh, hoặc đồng đội đang đánh boss | Mỗi người chỉ nhận tim của mình. Không ghi đè vị trí, lượt đánh, máu boss và tiến độ mới của người kia. |
| Tắt quảng cáo khẩn cấp | Dừng mời xem mới, tiếp tục xử lý những lượt đã cam kết. Game và nhiệm vụ hoạt động bình thường. |

## 6. Phạm vi phát triển

| Khu vực | Thay đổi dự kiến |
| --- | --- |
| `frontend/src/views/DungeonView.vue` | Thêm lựa chọn hồi sinh, hiệu ứng tim và cập nhật trạng thái cả khi phòng chờ hồi sinh. Khôi phục phiên khi người chơi quay lại. |
| `frontend/src/views/ArcadeHubView.vue` | Ô nhận xu, số lượt còn lại, thời gian chờ và hiệu ứng dùng lại từ `showCoinChange.ts`. |
| Vue dùng chung | Tạo `useRewardedAd` để quản lý quảng cáo, dọn sự kiện khi đổi trang, xử lý lỗi và khôi phục âm thanh. Có chế độ giả lập cho kiểm thử. |
| `DungeonService.java` | Xử lý `REVIVE_PENDING`, quyền hồi sinh theo từng người, hết hạn, từ chối và nhận lại trạng thái phòng. Dọn thử thách đã kết thúc, giữ nguyên bản đồ. |
| `EconomyService.java` | Dùng `adjustCoins` với lý do riêng `REWARDED_AD`. Không cộng vào tiến độ nhiệm vụ hoặc thống kê thành tích học. |
| Spring Boot + PostgreSQL | Thêm dịch vụ quản lý lượt, migration mới cho lịch sử thưởng, ràng buộc duy nhất theo mã lượt và mã giao dịch nhà cung cấp. Lưu người nhận, loại thưởng, ván liên quan, ngày tính hạn mức, trạng thái và thời điểm cấp. |

Tách ba công tắc bật tắt cho hồi sinh đơn, nhận xu và hồi sinh đôi. Giá trị thưởng, giới hạn ngày và thời gian chờ lấy từ cấu hình máy chủ. Nếu thay đổi cấu hình giữa lượt, vẫn giữ phần thưởng người chơi đã đồng ý.

## 7. Đo hiệu quả và quyết định mở rộng

**Tách báo cáo theo từng vị trí.** Theo dõi số lần đủ điều kiện, số lần có quảng cáo sẵn sàng, số lần tự nguyện xem, số lượt hiển thị do đối tác báo cáo, số lần được xác nhận và số lần đã trả thưởng. Đối chiếu mỗi ngày để phát hiện người xem đủ điều kiện nhưng chưa nhận quà.

| Câu hỏi | Chỉ số cần so sánh với nhóm chưa bật tính năng |
| --- | --- |
| Hồi sinh có đáng xem? | Tỷ lệ tiếp tục đánh sau khi hồi, tỷ lệ hoàn thành ván, vé dùng mỗi ngày, thời gian người chơi đôi phải chờ |
| Xu có làm lệch cân bằng? | Xu từ quảng cáo trên tổng xu phát hành, số nhiệm vụ học đã hoàn thành, số lượt ôn FSRS và số dư trung vị |
| Web có bị ảnh hưởng? | Thời gian tải game trên điện thoại, lỗi âm thanh, tỷ lệ thoát, số yêu cầu hỗ trợ vì thiếu thưởng |
| Có tạo doanh thu? | Doanh thu được đối tác ghi nhận theo vị trí, chi phí vận hành và doanh thu trên 1.000 phiên chơi |

**Ví dụ tính doanh thu**, chỉ để thử công thức. Với 1.000 lượt hiển thị hợp lệ mỗi ngày và eCPM giả định 20.000 đồng, doanh thu 30 ngày là `1.000 × 30 ÷ 1.000 × 20.000 = 600.000 đồng` trước chi phí và điều chỉnh. Dùng số hiển thị và eCPM thực tế từ đối tác khi có dữ liệu. Không dùng số lượt bấm nút xem để dự báo tiền thu.

### Thứ tự triển khai

- [ ] **Bước 1 · Kiểm chứng nhà cung cấp.** Kiểm tra tài khoản, định dạng video, thiết bị và đối chiếu xác nhận. Dùng quảng cáo thử nghiệm và ví giả lập.
- [ ] **Bước 2 · Hồi sinh đơn.** Thử nội bộ trên cả 4 bản đồ, gồm trường hợp còn đúng 5 hoặc 10 năng lượng, tải lại trang và hết thời hạn chờ.
- [ ] **Bước 3 · Nhận xu.** Sau khi đối soát ổn định, thử với 10% tài khoản đủ điều kiện trong 14 ngày. Giữ một nhóm đối chứng ổn định. Nếu ít dữ liệu, kéo dài thử nghiệm.
- [ ] **Bước 4 · Chơi đôi.** Kiểm tra bằng hai tài khoản độc lập, đặc biệt khi cả đội hết tim cùng lúc hoặc một người mở rương cuối trong lúc người kia xem.
- [ ] **Bước 5 · Quyết định.** Tắt ngay vị trí phát thưởng trùng, mất thưởng đã xác nhận hoặc làm kẹt phòng. Nếu tỷ lệ hoàn thành nhiệm vụ học giảm từ 5 điểm phần trăm so với nhóm đối chứng, tạm dừng mở rộng và kiểm tra nguyên nhân. Đây là ngưỡng cảnh báo đề xuất.
