import type { PlacementTierBreakdown } from '../stores/placement'

export type PlacementTier = keyof PlacementTierBreakdown

export interface PlacementOption {
  label: string
  value: string
}

export interface PlacementQuestion {
  id: string
  tier: PlacementTier
  tierLabel: string
  category: string
  promptVi: string
  promptZh?: string
  audioText?: string
  options: PlacementOption[]
  correctValue: string
}

export const QUESTIONS_PER_TIER = 5
export const TOTAL_EXAM_QUESTIONS = 20

const RECENT_HISTORY_KEY = 'holyy_placement_recent_q_v1'
const MAX_RECENT_HISTORY = 60

export const PLACEMENT_QUESTION_BANK: PlacementQuestion[] = [
  // =========================================================================
  // TIER 1: HSK 1 · Nhập môn (20 câu: h1b-01 .. h1b-20)
  // =========================================================================
  {
    id: 'h1b-01',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Nhận mặt chữ cơ bản',
    promptVi: 'Cụm chữ Hán này có nghĩa tiếng Việt là gì?',
    promptZh: '你好',
    audioText: '你好',
    options: [
      { value: 'a', label: 'Xin chào' },
      { value: 'b', label: 'Tạm biệt' },
      { value: 'c', label: 'Cảm ơn' },
      { value: 'd', label: 'Xin lỗi' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h1b-02',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Nghe & nhận diện từ',
    promptVi: 'Nghe phát âm hoặc đọc chữ sau và chọn nghĩa đúng:',
    promptZh: '老师',
    audioText: '老师',
    options: [
      { value: 'a', label: 'Bạn học' },
      { value: 'b', label: 'Giáo viên / Thầy cô' },
      { value: 'c', label: 'Bác sĩ' },
      { value: 'd', label: 'Học sinh' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1b-03',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Ngữ pháp sơ cấp',
    promptVi: 'Chọn chữ thích hợp điền vào chỗ trống: “Tôi là người Việt Nam.”',
    promptZh: '我 ____ 越南人。',
    options: [
      { value: 'a', label: '在' },
      { value: 'b', label: '有' },
      { value: 'c', label: '是' },
      { value: 'd', label: '去' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1b-04',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Nhận mặt chữ cơ bản',
    promptVi: 'Cụm từ lịch sự này dùng trong tình huống nào?',
    promptZh: '谢谢你',
    audioText: '谢谢你',
    options: [
      { value: 'a', label: 'Chúc ngủ ngon' },
      { value: 'b', label: 'Cảm ơn bạn' },
      { value: 'c', label: 'Không có gì' },
      { value: 'd', label: 'Hẹn gặp lại' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1b-05',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Nhận mặt chữ cơ bản',
    promptVi: 'Chọn nghĩa đúng của từ sau:',
    promptZh: '再见',
    audioText: '再见',
    options: [
      { value: 'a', label: 'Xin mời vào' },
      { value: 'b', label: 'Rất vui được gặp' },
      { value: 'c', label: 'Tạm biệt' },
      { value: 'd', label: 'Chào buổi sáng' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1b-06',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Từ vựng gia đình',
    promptVi: 'Từ nào sau đây có nghĩa là “mẹ”?',
    options: [
      { value: 'a', label: '爸爸' },
      { value: 'b', label: '妈妈' },
      { value: 'c', label: '哥哥' },
      { value: 'd', label: '姐姐' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1b-07',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Từ vựng giao tiếp',
    promptVi: 'Từ 朋友 trong câu “他是我的好朋友” nghĩa là gì?',
    promptZh: '他是我的好朋友。',
    audioText: '他是我的好朋友。',
    options: [
      { value: 'a', label: 'Bố' },
      { value: 'b', label: 'Thầy giáo' },
      { value: 'c', label: 'Bạn bè' },
      { value: 'd', label: 'Hàng xóm' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1b-08',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Nghe & nhận diện từ',
    promptVi: 'Cụm chữ Hán sau có nghĩa là gì?',
    promptZh: '喝茶',
    audioText: '喝茶',
    options: [
      { value: 'a', label: 'Ăn cơm' },
      { value: 'b', label: 'Uống trà' },
      { value: 'c', label: 'Đọc sách' },
      { value: 'd', label: 'Xem tivi' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1b-09',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Ngữ pháp sơ cấp',
    promptVi: 'Chọn chữ thích hợp để tạo thành câu hỏi Có/Không: “Bạn bận không?”',
    promptZh: '你忙 ____ ？',
    options: [
      { value: 'a', label: '吗' },
      { value: 'b', label: '呢' },
      { value: 'c', label: '吧' },
      { value: 'd', label: '的' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h1b-10',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Số đếm & Thời gian',
    promptVi: 'Cụm từ sau chỉ thời điểm nào?',
    promptZh: '明天',
    audioText: '明天',
    options: [
      { value: 'a', label: 'Hôm qua' },
      { value: 'b', label: 'Hôm nay' },
      { value: 'c', label: 'Ngày mai' },
      { value: 'd', label: 'Tuần sau' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1b-11',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Ngữ pháp sơ cấp',
    promptVi: 'Chọn động từ phù hợp cho câu: “Tôi ở nhà.”',
    promptZh: '我 ____ 家。',
    options: [
      { value: 'a', label: '叫' },
      { value: 'b', label: '在' },
      { value: 'c', label: '吃' },
      { value: 'd', label: '看' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1b-12',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Nghề nghiệp cơ bản',
    promptVi: 'Người làm nghề nào được nhắc tới dưới đây?',
    promptZh: '医生',
    audioText: '医生',
    options: [
      { value: 'a', label: 'Tài xế' },
      { value: 'b', label: 'Nhân viên' },
      { value: 'c', label: 'Bác sĩ' },
      { value: 'd', label: 'Kỹ sư' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1b-13',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Từ vựng ăn uống',
    promptVi: 'Món nào sau đây là “quả táo”?',
    options: [
      { value: 'a', label: '米饭' },
      { value: 'b', label: '苹果' },
      { value: 'c', label: '牛奶' },
      { value: 'd', label: '西瓜' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1b-14',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Ngữ pháp sơ cấp',
    promptVi: 'Chọn từ để hỏi thích hợp: “Tên bạn là gì?”',
    promptZh: '你叫 ____ 名字？',
    options: [
      { value: 'a', label: '谁' },
      { value: 'b', label: '哪' },
      { value: 'c', label: '什么' },
      { value: 'd', label: '几' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1b-15',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Đọc hiểu câu ngắn',
    promptVi: 'Câu dưới đây có nghĩa là gì?',
    promptZh: '他很喜欢看书。',
    audioText: '他很喜欢看书。',
    options: [
      { value: 'a', label: 'Anh ấy không thích đi học.' },
      { value: 'b', label: 'Anh ấy rất thích đọc sách.' },
      { value: 'c', label: 'Anh ấy đang viết thư.' },
      { value: 'd', label: 'Anh ấy muốn mua bút.' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1b-16',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Ngữ pháp sở hữu',
    promptVi: 'Chọn trợ từ thích hợp cho câu: “Sách tiếng Hán của tôi.”',
    promptZh: '我 ____ 汉语书。',
    options: [
      { value: 'a', label: '的' },
      { value: 'b', label: '了' },
      { value: 'c', label: '吗' },
      { value: 'd', label: '和' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h1b-17',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Địa điểm quen thuộc',
    promptVi: 'Từ 学校 chỉ nơi nào?',
    promptZh: '学校',
    audioText: '学校',
    options: [
      { value: 'a', label: 'Bệnh viện' },
      { value: 'b', label: 'Trường học' },
      { value: 'c', label: 'Công viên' },
      { value: 'd', label: 'Nhà hàng' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1b-18',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Phủ định cơ bản',
    promptVi: 'Chọn từ phủ định đúng cho động từ 有: “Tôi không có tiền.”',
    promptZh: '我 ____ 钱。',
    options: [
      { value: 'a', label: '不有' },
      { value: 'b', label: '别有' },
      { value: 'c', label: '没有' },
      { value: 'd', label: '不是' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1b-19',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Ngữ pháp hỏi số lượng',
    promptVi: 'Điền từ hỏi phù hợp: “Bây giờ là mấy giờ?”',
    promptZh: '现在 ____ 点？',
    options: [
      { value: 'a', label: '几' },
      { value: 'b', label: '谁' },
      { value: 'c', label: '哪儿' },
      { value: 'd', label: '怎么' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h1b-20',
    tier: 'hsk1Basic',
    tierLabel: 'HSK 1 · Nhập môn',
    category: 'Đọc hiểu câu ngắn',
    promptVi: 'Câu chào hỏi sau có nghĩa là gì?',
    promptZh: '认识你很高兴。',
    audioText: '认识你很高兴。',
    options: [
      { value: 'a', label: 'Lâu rồi không gặp bạn.' },
      { value: 'b', label: 'Xin lỗi đã làm phiền bạn.' },
      { value: 'c', label: 'Quen biết bạn tôi rất vui.' },
      { value: 'd', label: 'Hôm nay bạn có khỏe không?' },
    ],
    correctValue: 'c',
  },

  // =========================================================================
  // TIER 2: HSK 1 · Chuẩn 3.0 mở rộng (20 câu: h1u-01 .. h1u-20)
  // =========================================================================
  {
    id: 'h1u-01',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Từ vựng HSK 1 ver 3.0',
    promptVi: 'Từ mới trong HSK 1 bản 3.0 dưới đây có nghĩa là gì?',
    promptZh: '超市',
    audioText: '超市',
    options: [
      { value: 'a', label: 'Hiệu sách' },
      { value: 'b', label: 'Siêu thị' },
      { value: 'c', label: 'Rạp chiếu phim' },
      { value: 'd', label: 'Nhà hàng' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1u-02',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Thời gian & sinh hoạt',
    promptVi: 'Chọn đáp án hoàn thành câu: “7 giờ sáng tôi thức dậy ăn sáng.”',
    promptZh: '早上七点我 ____ 吃早饭。',
    options: [
      { value: 'a', label: '下班' },
      { value: 'b', label: '看病' },
      { value: 'c', label: '上班' },
      { value: 'd', label: '起床' },
    ],
    correctValue: 'd',
  },
  {
    id: 'h1u-03',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Đọc hiểu câu ngắn',
    promptVi: 'Câu sau diễn đạt nội dung nào?',
    promptZh: '今天有点儿冷，我想穿新衣服，坐火车去北京。',
    audioText: '今天有点儿冷，我想穿新衣服，坐火车去北京。',
    options: [
      { value: 'a', label: 'Hôm nay rất nóng, tôi lái xe tới siêu thị mua quần áo.' },
      { value: 'b', label: 'Ngày mai trời mưa, tôi ở nhà nghỉ ngơi xem phim.' },
      { value: 'c', label: 'Hôm nay hơi lạnh, tôi muốn mặc áo mới đi tàu hỏa tới Bắc Kinh.' },
      { value: 'd', label: 'Hôm qua tôi đi máy bay về nhà thăm bố mẹ.' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1u-04',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Từ vựng HSK 1 ver 3.0',
    promptVi: 'Từ nào sau đây có nghĩa là “rẻ”?',
    options: [
      { value: 'a', label: '便宜' },
      { value: 'b', label: '非常' },
      { value: 'c', label: '明白' },
      { value: 'd', label: '高兴' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h1u-05',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Công việc & Sinh hoạt',
    promptVi: 'Chọn cụm động từ phù hợp: “Bố 8 giờ sáng đi làm, 5 giờ chiều tan làm.”',
    promptZh: '爸爸早上八点 ____ ，下午五点下班。',
    options: [
      { value: 'a', label: '上课' },
      { value: 'b', label: '上班' },
      { value: 'c', label: '下课' },
      { value: 'd', label: '睡觉' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1u-06',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Ẩm thực HSK 1 ver 3.0',
    promptVi: 'Món ăn nào được nhắc đến dưới đây?',
    promptZh: '饺子',
    audioText: '饺子',
    options: [
      { value: 'a', label: 'Trứng gà' },
      { value: 'b', label: 'Bánh mì' },
      { value: 'c', label: 'Sủi cảo / Bánh chẻo' },
      { value: 'd', label: 'Mì sợi' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1u-07',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Thời lượng hành động',
    promptVi: 'Chọn đáp án đúng để nói: “Hôm nay tôi học tiếng Hán 2 tiếng đồng hồ.”',
    promptZh: '今天我学了两个 ____ 汉语。',
    options: [
      { value: 'a', label: '点' },
      { value: 'b', label: '分钟' },
      { value: 'c', label: '小时' },
      { value: 'd', label: '时候' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1u-08',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Thì tiếp diễn',
    promptVi: 'Câu nào diễn đạt đúng “Mẹ đang nấu bữa tối đấy!”?',
    options: [
      { value: 'a', label: '妈妈正在做晚饭呢！' },
      { value: 'b', label: '妈妈以前做晚饭了！' },
      { value: 'c', label: '妈妈明年做晚饭吧！' },
      { value: 'd', label: '妈妈没有做晚饭吗？' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h1u-09',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Sức khỏe cơ bản',
    promptVi: 'Chọn cụm đúng cho câu: “Hôm qua tôi bị ốm rồi, đi bệnh viện khám bệnh.”',
    promptZh: '昨天我 ____ 了，去医院看病。',
    options: [
      { value: 'a', label: '生气' },
      { value: 'b', label: '生病' },
      { value: 'c', label: '上学' },
      { value: 'd', label: '唱歌' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1u-10',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Phó từ mức độ',
    promptVi: 'Điền từ thích hợp trước tính từ: “Sáng nay bên ngoài hơi lạnh.”',
    promptZh: '今天早上外边 ____ 冷。',
    options: [
      { value: 'a', label: '一下' },
      { value: 'b', label: '有点儿' },
      { value: 'c', label: '一些' },
      { value: 'd', label: '一半' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1u-11',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Lượng từ trang phục',
    promptVi: 'Chọn lượng từ đúng cho áo quần: “Tôi đã mua hai chiếc áo mới.”',
    promptZh: '我买了两 ____ 新衣服。',
    options: [
      { value: 'a', label: '本' },
      { value: 'b', label: '只' },
      { value: 'c', label: '件' },
      { value: 'd', label: '口' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1u-12',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Từ vựng giao tiếp',
    promptVi: 'Khi đối phương nói xin lỗi và bạn muốn đáp “Không sao đâu, tối nay tôi rảnh”, câu nào hợp lý nhất?',
    options: [
      { value: 'a', label: '没事，我今天晚上有空。' },
      { value: 'b', label: '再见，我昨天晚上生病了。' },
      { value: 'c', label: '不要买，这个东西太贵了。' },
      { value: 'd', label: '请问，北京饭店在哪里？' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h1u-13',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Kính ngữ & Đại từ',
    promptVi: 'Khi chào hỏi thầy cô lớn tuổi một cách lễ phép, bạn nên dùng đại từ nào?',
    options: [
      { value: 'a', label: '它们' },
      { value: 'b', label: '您' },
      { value: 'c', label: '那些' },
      { value: 'd', label: '这儿' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1u-14',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Nghe & nhận diện từ',
    promptVi: 'Địa điểm sau đây là nơi nào?',
    promptZh: '电影院',
    audioText: '电影院',
    options: [
      { value: 'a', label: 'Bệnh viện' },
      { value: 'b', label: 'Thư viện' },
      { value: 'c', label: 'Rạp chiếu phim' },
      { value: 'd', label: 'Nhà ga tàu hỏa' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1u-15',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Gia đình & Nhân khẩu',
    promptVi: 'Lượng từ nào dùng để hỏi số thành viên trong gia đình: “Nhà bạn có mấy người?”',
    promptZh: '你家有几 ____ 人？',
    options: [
      { value: 'a', label: '口' },
      { value: 'b', label: '条' },
      { value: 'c', label: '页' },
      { value: 'd', label: '张' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h1u-16',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Thời tiết & Du lịch',
    promptVi: 'Câu dưới đây mô tả thời tiết như thế nào?',
    promptZh: '北京今天下大雪了，外面真漂亮！',
    audioText: '北京今天下大雪了，外面真漂亮！',
    options: [
      { value: 'a', label: 'Bắc Kinh hôm nay mưa rất to.' },
      { value: 'b', label: 'Bắc Kinh hôm nay có tuyết rơi lớn, bên ngoài rất đẹp.' },
      { value: 'c', label: 'Bắc Kinh hôm nay gió lớn, trời rất nóng.' },
      { value: 'd', label: 'Bắc Kinh ngày mai nắng đẹp.' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1u-17',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Từ vựng HSK 1 ver 3.0',
    promptVi: 'Từ 休息 trong câu “你太忙了，休息一下吧” có nghĩa là gì?',
    promptZh: '你太忙了，休息一下吧！',
    audioText: '你太忙了，休息一下吧！',
    options: [
      { value: 'a', label: 'Tăng ca' },
      { value: 'b', label: 'Luyện tập' },
      { value: 'c', label: 'Nghỉ ngơi' },
      { value: 'd', label: 'Chạy bộ' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1u-18',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Lượng từ đồ ăn',
    promptVi: 'Món 面条儿 trong bữa trưa là món gì?',
    promptZh: '中午我吃面条儿。',
    audioText: '中午我吃面条儿。',
    options: [
      { value: 'a', label: 'Cơm trắng' },
      { value: 'b', label: 'Bánh bao' },
      { value: 'c', label: 'Mì sợi' },
      { value: 'd', label: 'Cháo nóng' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h1u-19',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Số thứ tự & Đọc hiểu',
    promptVi: 'Chọn đáp án đúng cho câu: “Tôi viết chữ Hán thứ nhất.”',
    promptZh: '我写 ____ 个汉字。',
    options: [
      { value: 'a', label: '第' },
      { value: 'b', label: '第一' },
      { value: 'c', label: '最一' },
      { value: 'd', label: '还一' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h1u-20',
    tier: 'hsk1Upper',
    tierLabel: 'HSK 1 · Chuẩn 3.0',
    category: 'Đọc hiểu đoạn ngắn',
    promptVi: 'Chọn câu dịch đúng cho câu sau:',
    promptZh: '哥哥是大学生，妹妹是中学生，弟弟是小学生。',
    audioText: '哥哥是大学生，妹妹是中学生，弟弟是小学生。',
    options: [
      { value: 'a', label: 'Anh trai là thầy giáo, em gái học đại học, em trai ở nhà.' },
      { value: 'b', label: 'Anh trai là sinh viên đại học, em gái là học sinh trung học, em trai là học sinh tiểu học.' },
      { value: 'c', label: 'Cả ba anh em đều đang học cùng một trường tiểu học.' },
      { value: 'd', label: 'Em gái đã tốt nghiệp đại học và đang đi làm ở công ty.' },
    ],
    correctValue: 'b',
  },

  // =========================================================================
  // TIER 3: HSK 2 · Sơ trung cấp (20 câu: h2-01 .. h2-20)
  // =========================================================================
  {
    id: 'h2-01',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Câu so sánh HSK 2',
    promptVi: 'Chọn câu diễn đạt đúng: “Anh trai cao hơn tôi.”',
    options: [
      { value: 'a', label: '哥哥比我高。' },
      { value: 'b', label: '哥哥和我一样高。' },
      { value: 'c', label: '我比哥哥高。' },
      { value: 'd', label: '哥哥高比我。' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h2-02',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Trợ từ động thái HSK 2',
    promptVi: 'Chọn đáp án đúng hoàn thành câu: “Tôi từng đi Bắc Kinh rồi.”',
    promptZh: '我 ____ 北京。',
    options: [
      { value: 'a', label: '去着' },
      { value: 'b', label: '去过' },
      { value: 'c', label: '正在去' },
      { value: 'd', label: '要去着' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h2-03',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Từ nối & Nghĩa từ HSK 2',
    promptVi: 'Đọc câu sau và chọn nghĩa phù hợp nhất:',
    promptZh: '虽然外边下雨，但是他还是骑自行车去上班。',
    audioText: '虽然外边下雨，但是他还是骑自行车去上班。',
    options: [
      { value: 'a', label: 'Vì bên ngoài trời mưa nên anh ấy nghỉ làm ở nhà.' },
      { value: 'b', label: 'Nếu trời không mưa thì anh ấy sẽ đi bộ đi học.' },
      { value: 'c', label: 'Trời vừa hết mưa là anh ấy tan làm về nhà ngay.' },
      { value: 'd', label: 'Tuy bên ngoài trời mưa nhưng anh ấy vẫn đạp xe đi làm.' },
    ],
    correctValue: 'd',
  },
  {
    id: 'h2-04',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Quan hệ nhân quả HSK 2',
    promptVi: 'Điền cặp liên từ đúng: “Bởi vì hôm nay bị cảm nên tôi không đi chạy bộ.”',
    promptZh: '____ 今天感冒了，____ 我不去跑步了。',
    options: [
      { value: 'a', label: '虽然……但是……' },
      { value: 'b', label: '因为……所以……' },
      { value: 'c', label: '不仅……而且……' },
      { value: 'd', label: '如果……就……' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h2-05',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Khoảng cách HSK 2',
    promptVi: 'Chọn giới từ chỉ khoảng cách thích hợp: “Nhà tôi cách trường học rất gần.”',
    promptZh: '我家 ____ 学校很近。',
    options: [
      { value: 'a', label: '往' },
      { value: 'b', label: '从' },
      { value: 'c', label: '离' },
      { value: 'd', label: '跟' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h2-06',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Chỉ đường HSK 2',
    promptVi: 'Chọn cụm phù hợp để chỉ đường: “Đi thẳng về phía trước rồi rẽ sang bên phải.”',
    promptZh: '一直 ____ 前走，再往右边拐。',
    options: [
      { value: 'a', label: '往' },
      { value: 'b', label: '离' },
      { value: 'c', label: '被' },
      { value: 'd', label: '比' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h2-07',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Diễn tả biến đổi HSK 2',
    promptVi: 'Câu “他的汉语说得越来越好了” diễn đạt ý gì?',
    promptZh: '他的汉语说得越来越好了。',
    audioText: '他的汉语说得越来越好了。',
    options: [
      { value: 'a', label: 'Tiếng Hán của anh ấy lúc nói tốt lúc không.' },
      { value: 'b', label: 'Tiếng Hán của anh ấy nói càng ngày càng tốt hơn.' },
      { value: 'c', label: 'Anh ấy mới bắt đầu học nói tiếng Hán.' },
      { value: 'd', label: 'Anh ấy nói tiếng Hán giỏi nhất lớp.' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h2-08',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Trạng thái duy trì HSK 2',
    promptVi: 'Chọn hậu tố đúng biểu thị trạng thái duy trì: “Cửa phòng đang mở kia kìa.”',
    promptZh: '房间的门开 ____ 呢。',
    options: [
      { value: 'a', label: '过' },
      { value: 'b', label: '着' },
      { value: 'c', label: '完' },
      { value: 'd', label: '好' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h2-09',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Bổ ngữ kết quả HSK 2',
    promptVi: 'Chọn bổ ngữ đúng cho câu: “Quyển sách này tôi đã đọc xong rồi.”',
    promptZh: '这本书我已经看 ____ 了。',
    options: [
      { value: 'a', label: '着' },
      { value: 'b', label: '完' },
      { value: 'c', label: '过' },
      { value: 'd', label: '在' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h2-10',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Bổ ngữ trình độ HSK 2',
    promptVi: 'Chọn trợ từ kết cấu đúng: “Chị gái hát cực kỳ hay.”',
    promptZh: '姐姐唱 ____ 真好听。',
    options: [
      { value: 'a', label: '的' },
      { value: 'b', label: '得' },
      { value: 'c', label: '地' },
      { value: 'd', label: '着' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h2-11',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Câu hỏi lựa chọn HSK 2',
    promptVi: 'Trong câu hỏi lựa chọn “Bạn uống cà phê hay là uống trà?”, cần dùng từ nào?',
    promptZh: '你喝咖啡 ____ 喝茶？',
    options: [
      { value: 'a', label: '或者' },
      { value: 'b', label: '还是' },
      { value: 'c', label: '因为' },
      { value: 'd', label: '而且' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h2-12',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Động từ sai khiến HSK 2',
    promptVi: 'Câu “妈妈让我早点儿睡觉” nghĩa là gì?',
    promptZh: '妈妈让我早点儿睡觉。',
    audioText: '妈妈让我早点儿睡觉。',
    options: [
      { value: 'a', label: 'Mẹ muốn cùng tôi đi ngủ sớm.' },
      { value: 'b', label: 'Mẹ bảo tôi đi ngủ sớm một chút.' },
      { value: 'c', label: 'Mẹ hỏi tôi mấy giờ mới đi ngủ.' },
      { value: 'd', label: 'Tôi nhắc mẹ đừng ngủ muộn quá.' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h2-13',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Từ vựng HSK 2',
    promptVi: 'Từ nào chỉ động tác “bảo, cho biết, nói với”?',
    options: [
      { value: 'a', label: '告诉' },
      { value: 'b', label: '希望' },
      { value: 'c', label: '准备' },
      { value: 'd', label: '休息' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h2-14',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Từ vựng thời gian HSK 2',
    promptVi: 'Phó từ 刚才 trong “刚才我看见王老师了” có nghĩa là gì?',
    promptZh: '刚才我看见王老师了。',
    audioText: '刚才我看见王老师了。',
    options: [
      { value: 'a', label: 'Một lát nữa' },
      { value: 'b', label: 'Vừa nãy / Lúc nãy' },
      { value: 'c', label: 'Thường xuyên' },
      { value: 'd', label: 'Cuối cùng' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h2-15',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Sở thích & Cụm cố định',
    promptVi: 'Hoàn thành cụm diễn đạt “hứng thú với thư pháp Trung Quốc”:',
    promptZh: '我对中国书法很感 ____ 。',
    options: [
      { value: 'a', label: '意思' },
      { value: 'b', label: '兴趣' },
      { value: 'c', label: '清楚' },
      { value: 'd', label: '希望' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h2-16',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Thời gian trước sau HSK 2',
    promptVi: 'Điền từ đúng để diễn đạt: “Trước khi ăn cơm phải rửa tay.”',
    promptZh: '吃饭 ____ 要洗手。',
    options: [
      { value: 'a', label: '以前' },
      { value: 'b', label: '以后' },
      { value: 'c', label: '时候' },
      { value: 'd', label: '一边' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h2-17',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Từ vựng HSK 2',
    promptVi: 'Cụm từ sau đây chỉ điều gì?',
    promptZh: '公共汽车',
    audioText: '公共汽车',
    options: [
      { value: 'a', label: 'Tàu điện ngầm' },
      { value: 'b', label: 'Xe đạp' },
      { value: 'c', label: 'Xe buýt công cộng' },
      { value: 'd', label: 'Xe taxi' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h2-18',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Tần suất hành động HSK 2',
    promptVi: 'Chọn lượng từ đúng khi nói: “Bộ phim này tôi xem 2 lần rồi.”',
    promptZh: '这个电影我看了两 ____ 。',
    options: [
      { value: 'a', label: '次' },
      { value: 'b', label: '件' },
      { value: 'c', label: '元' },
      { value: 'd', label: '张' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h2-19',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Cấu trúc tổng quát HSK 2',
    promptVi: 'Điền cặp từ phù hợp: “Mỗi ngày tôi đều luyện đọc 30 phút.”',
    promptZh: '我 ____ 天 ____ 练习读三十分钟。',
    options: [
      { value: 'a', label: '每……都……' },
      { value: 'b', label: '最……也……' },
      { value: 'c', label: '越……越……' },
      { value: 'd', label: '先……再……' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h2-20',
    tier: 'hsk2',
    tierLabel: 'HSK 2 · Sơ trung cấp',
    category: 'Đọc hiểu đoạn ngắn HSK 2',
    promptVi: 'Đọc câu sau và chọn ý chính xác:',
    promptZh: '下课以后，小丽打算先去办公室问老师几个问题，然后再回宿舍打扫房间。',
    audioText: '下课以后，小丽打算先去办公室问老师几个问题，然后再回宿舍打扫房间。',
    options: [
      { value: 'a', label: 'Tiểu Lệ dọn dẹp phòng trước khi đến lớp học.' },
      { value: 'b', label: 'Sau khi tan học, Tiểu Lệ định đến văn phòng hỏi thầy cô mấy câu rồi mới về ký túc xá dọn phòng.' },
      { value: 'c', label: 'Thầy giáo hẹn Tiểu Lệ đến ký túc xá để kiểm tra bài tập.' },
      { value: 'd', label: 'Tiểu Lệ không hỏi được bài thầy giáo nên đi thẳng về nhà.' },
    ],
    correctValue: 'b',
  },

  // =========================================================================
  // TIER 4: HSK 3 · Trung cấp sơ kỳ (20 câu: h3-01 .. h3-20)
  // =========================================================================
  {
    id: 'h3-01',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Cấu trúc câu HSK 3',
    promptVi: 'Chọn giới từ thích hợp để hoàn thành câu: “Làm ơn đặt quyển sách lên trên bàn.”',
    promptZh: '请 ____ 这本书放在桌子上。',
    options: [
      { value: 'a', label: '被' },
      { value: 'b', label: '给' },
      { value: 'c', label: '把' },
      { value: 'd', label: '让' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h3-02',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Từ vựng HSK 3',
    promptVi: 'Từ vựng 习惯 trong câu “我已经习惯这里的生活了” có nghĩa là gì?',
    promptZh: '我已经习惯这里的生活了。',
    audioText: '我已经习惯这里的生活了。',
    options: [
      { value: 'a', label: 'Lo lắng' },
      { value: 'b', label: 'Quen với / Thói quen' },
      { value: 'c', label: 'Từ bỏ' },
      { value: 'd', label: 'Chuẩn bị' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h3-03',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Đọc hiểu đoạn ngắn HSK 3',
    promptVi: 'Ý chính của đoạn ngắn sau là gì?',
    promptZh: '为了提高汉语水平，他每天坚持听录音、写汉字，周末还跟中国朋友聊天。',
    audioText: '为了提高汉语水平，他每天坚持听录音、写汉字，周末还跟中国朋友聊天。',
    options: [
      { value: 'a', label: 'Vì bài tập tiếng Hán quá khó nên cuối tuần anh ấy không muốn đi gặp bạn bè.' },
      { value: 'b', label: 'Anh ấy chỉ học nói vào cuối tuần chứ không tập viết chữ Hán.' },
      { value: 'c', label: 'Để nâng cao trình độ tiếng Hán, anh ấy kiên trì nghe, viết chữ Hán mỗi ngày và trò chuyện với bạn Trung Quốc cuối tuần.' },
      { value: 'd', label: 'Bạn Trung Quốc của anh ấy đang học tiếng Việt mỗi ngày.' },
    ],
    correctValue: 'c',
  },
  {
    id: 'h3-04',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Câu bị động HSK 3',
    promptVi: 'Chọn giới từ phù hợp cho câu bị động: “Chiếc bánh mì bị chú mèo nhỏ ăn mất rồi!”',
    promptZh: '面包 ____ 小猫吃掉了！',
    options: [
      { value: 'a', label: '把' },
      { value: 'b', label: '被' },
      { value: 'c', label: '向' },
      { value: 'd', label: '离' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h3-05',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Cấu trúc câu ghép HSK 3',
    promptVi: 'Điền cặp từ thích hợp: “Ngoài tiếng Hán ra, cô ấy còn biết nói tiếng Nhật nữa.”',
    promptZh: '____ 汉语 ____ ，她还会说日语。',
    options: [
      { value: 'a', label: '虽然……但是……' },
      { value: 'b', label: '除了……以外……' },
      { value: 'c', label: '只要……就……' },
      { value: 'd', label: '不是……而是……' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h3-06',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Hành động song song HSK 3',
    promptVi: 'Chọn cấu trúc đúng cho câu: “Anh ấy vừa nghe nhạc vừa ôn bài.”',
    promptZh: '他 ____ 听音乐 ____ 复习课文。',
    options: [
      { value: 'a', label: '一边……一边……' },
      { value: 'b', label: '又……又……' },
      { value: 'c', label: '先……然后……' },
      { value: 'd', label: '不但……而且……' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h3-07',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Cấu trúc điều kiện HSK 3',
    promptVi: 'Chọn cặp liên từ điều kiện đúng: “Chỉ cần kiên trì luyện viết mỗi ngày thì nhất định sẽ tiến bộ.”',
    promptZh: '____ 每天坚持练写，____ 一定会进步。',
    options: [
      { value: 'a', label: '只有……才……' },
      { value: 'b', label: '只要……就……' },
      { value: 'c', label: '即使……也……' },
      { value: 'd', label: '无论……都……' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h3-08',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Cấu trúc điều kiện HSK 3',
    promptVi: 'Câu “只有认真准备，才能取得好成绩” nhấn mạnh điều gì?',
    promptZh: '只有认真准备，才能取得好成绩。',
    audioText: '只有认真准备，才能取得好成绩。',
    options: [
      { value: 'a', label: 'Dù không chuẩn bị kỹ cũng có thể đạt điểm cao.' },
      { value: 'b', label: 'Chỉ khi chuẩn bị nghiêm túc mới có thể đạt thành tích tốt.' },
      { value: 'c', label: 'Càng chuẩn bị lâu thì bài thi càng khó hơn.' },
      { value: 'd', label: 'Ai thi xong sớm hơn sẽ được điểm cao hơn.' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h3-09',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Tương quan biến đổi HSK 3',
    promptVi: 'Hoàn thành câu: “Thời tiết càng lúc càng ấm lên rồi.” (hoặc “Càng đi lên cao phong cảnh càng đẹp.”)',
    promptZh: '爬得 ____ 高，风景 ____ 美。',
    options: [
      { value: 'a', label: '最……更……' },
      { value: 'b', label: '越……越……' },
      { value: 'c', label: '很……也……' },
      { value: 'd', label: '刚……就……' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h3-10',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Từ vựng HSK 3',
    promptVi: 'Cụm từ 终于 trong “我们终于找到车站了” diễn tả sắc thái nào?',
    promptZh: '我们终于找到车站了。',
    audioText: '我们终于找到车站了。',
    options: [
      { value: 'a', label: 'Bỗng nhiên tìm thấy không ngờ' },
      { value: 'b', label: 'Cuối cùng cũng tìm thấy (sau quá trình chờ đợi/nỗ lực)' },
      { value: 'c', label: 'Suýt chút nữa thì quên mất' },
      { value: 'd', label: 'Vẫn chưa tìm thấy đâu cả' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h3-11',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Từ vựng HSK 3',
    promptVi: 'Từ 影响 trong câu “熬夜会影响身体健康” có nghĩa là gì?',
    promptZh: '熬夜会影响身体健康。',
    audioText: '熬夜会影响身体健康。',
    options: [
      { value: 'a', label: 'Bảo vệ' },
      { value: 'b', label: 'Ảnh hưởng / Tác động' },
      { value: 'c', label: 'Khuyến khích' },
      { value: 'd', label: 'So sánh' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h3-12',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Từ vựng trừu tượng HSK 3',
    promptVi: 'Danh từ 环境 dùng để nói về khái niệm nào?',
    promptZh: '这里的学习环境真安静。',
    audioText: '这里的学习环境真安静。',
    options: [
      { value: 'a', label: 'Kinh nghiệm' },
      { value: 'b', label: 'Môi trường / Hoàn cảnh' },
      { value: 'c', label: 'Lịch trình' },
      { value: 'd', label: 'Thái độ' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h3-13',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Từ vựng HSK 3',
    promptVi: 'Từ nào sau đây mang nghĩa “quan tâm / chăm lo”?',
    options: [
      { value: 'a', label: '关心' },
      { value: 'b', label: '放心' },
      { value: 'c', label: '决定' },
      { value: 'd', label: '发现' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h3-14',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Động từ HSK 3',
    promptVi: 'Chọn động từ phù hợp: “Cô ấy quyết định tháng sau sẽ đi Thượng Hải làm việc.”',
    promptZh: '她 ____ 下个月去上海工作。',
    options: [
      { value: 'a', label: '需要' },
      { value: 'b', label: '决定' },
      { value: 'c', label: '经过' },
      { value: 'd', label: '改变' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h3-15',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Phó từ chỉ thời gian HSK 3',
    promptVi: 'Điền phó từ thích hợp: “Trận mưa vừa mới tạnh, cầu vồng liền xuất hiện.”',
    promptZh: '雨 ____ 停，天上就出现了彩虹。',
    options: [
      { value: 'a', label: '刚' },
      { value: 'b', label: '才' },
      { value: 'c', label: '一直' },
      { value: 'd', label: '曾经' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h3-16',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Bổ ngữ khả năng HSK 3',
    promptVi: 'Câu “这么多菜，我们两个人吃不完” nghĩa là gì?',
    promptZh: '这么多菜，我们两个人吃不完。',
    audioText: '这么多菜，我们两个人吃不完。',
    options: [
      { value: 'a', label: 'Hai người chúng ta muốn gọi thêm nhiều món hơn nữa.' },
      { value: 'b', label: 'Nhiều món thế này, hai người chúng ta ăn không hết nổi đâu.' },
      { value: 'c', label: 'Hai người chúng ta đã ăn xong hết từ lâu rồi.' },
      { value: 'd', label: 'Các món ăn hôm nay không hợp khẩu vị của hai người.' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h3-17',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Từ vựng HSK 3',
    promptVi: 'Trong câu “不管发生什么事，我都会支持你”, từ 不管 mang nghĩa gì?',
    promptZh: '不管发生什么事，我都会支持你。',
    audioText: '不管发生什么事，我都会支持你。',
    options: [
      { value: 'a', label: 'Bất kể / Dù cho' },
      { value: 'b', label: 'Không cẩn thận' },
      { value: 'c', label: 'Hầu như không' },
      { value: 'd', label: 'Ngược lại' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h3-18',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Từ vựng HSK 3',
    promptVi: 'Chọn từ có nghĩa “cẩn thận / tỉ mỉ” trong ngữ cảnh kiểm tra bài làm:',
    promptZh: '交卷前一定要 ____ 检查一遍。',
    options: [
      { value: 'a', label: '仔细' },
      { value: 'b', label: '热情' },
      { value: 'c', label: '难过' },
      { value: 'd', label: '奇怪' },
    ],
    correctValue: 'a',
  },
  {
    id: 'h3-19',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Đọc hiểu đoạn ngắn HSK 3',
    promptVi: 'Theo đoạn sau, tại sao anh ấy đi làm bằng tàu điện ngầm?',
    promptZh: '早上坐公共汽车常常堵车，所以我现在宁愿早起十分钟，坐地铁去公司，这样既准时又方便。',
    audioText: '早上坐公共汽车常常堵车，所以我现在宁愿早起十分钟，坐地铁去公司，这样既准时又方便。',
    options: [
      { value: 'a', label: 'Vì nhà anh ấy ngay đối diện công ty nên đi tàu điện miễn phí.' },
      { value: 'b', label: 'Vì xe buýt buổi sáng hay kẹt xe, đi tàu điện ngầm vừa đúng giờ vừa tiện.' },
      { value: 'c', label: 'Vì tàu điện ngầm đến chậm hơn xe buýt 10 phút.' },
      { value: 'd', label: 'Vì công ty không cho phép nhân viên đi xe buýt.' },
    ],
    correctValue: 'b',
  },
  {
    id: 'h3-20',
    tier: 'hsk3',
    tierLabel: 'HSK 3 · Trung cấp sơ kỳ',
    category: 'Đọc hiểu đoạn ngắn HSK 3',
    promptVi: 'Đoạn văn sau khuyên người học điều gì?',
    promptZh: '学外语不能怕犯错，如果不敢开口说，就算背了很多生词，也很难真正用起来。',
    audioText: '学外语不能怕犯错，如果不敢开口说，就算背了很多生词，也很难真正用起来。',
    options: [
      { value: 'a', label: 'Chỉ cần chép thật nhiều từ mới thì tự khắc sẽ nói lưu loát.' },
      { value: 'b', label: 'Học ngoại ngữ đừng sợ sai; nếu không dám mở miệng nói thì dù thuộc nhiều từ vẫn khó dùng được.' },
      { value: 'c', label: 'Khi nói ngoại ngữ tuyệt đối không được phép mắc bất kỳ lỗi nào.' },
      { value: 'd', label: 'Không nên học từ mới trước khi luyện nghe.' },
    ],
    correctValue: 'b',
  },
]

function shuffleArray<T>(items: T[]): T[] {
  const arr = [...items]
  for (let i = arr.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1))
    const tmp = arr[i]
    arr[i] = arr[j]
    arr[j] = tmp
  }
  return arr
}

function readRecentHistory(): string[] {
  try {
    const raw = localStorage.getItem(RECENT_HISTORY_KEY)
    if (!raw) return []
    const parsed = JSON.parse(raw)
    return Array.isArray(parsed) ? parsed.filter((x): x is string => typeof x === 'string') : []
  } catch {
    return []
  }
}

function writeRecentHistory(ids: string[]) {
  try {
    localStorage.setItem(RECENT_HISTORY_KEY, JSON.stringify(ids.slice(-MAX_RECENT_HISTORY)))
  } catch {
    // ignore storage quota errors
  }
}

function shuffleQuestionOptions(q: PlacementQuestion): PlacementQuestion {
  const letters = ['a', 'b', 'c', 'd']
  const correctLabel = q.options.find((o) => o.value === q.correctValue)?.label ?? q.options[0]?.label
  const shuffled = shuffleArray(q.options)
  const reindexed = shuffled.map((opt, idx) => ({
    label: opt.label,
    value: letters[idx] ?? String(idx + 1),
  }))
  const newCorrect = reindexed.find((opt) => opt.label === correctLabel)?.value ?? 'a'

  return {
    ...q,
    options: reindexed,
    correctValue: newCorrect,
  }
}

/**
 * Rút ngẫu nhiên 20 câu (5 câu mỗi bậc HSK 1 nhập môn -> HSK 1 3.0 -> HSK 2 -> HSK 3),
 * ưu tiên câu chưa xuất hiện gần đây và xáo trộn thứ tự 4 đáp án A/B/C/D.
 */
export function drawPlacementExam(): PlacementQuestion[] {
  const tiers: PlacementTier[] = ['hsk1Basic', 'hsk1Upper', 'hsk2', 'hsk3']
  const recentSet = new Set(readRecentHistory())
  const drawn: PlacementQuestion[] = []
  let exhaustedAllUnseen = false

  for (const tier of tiers) {
    const pool = PLACEMENT_QUESTION_BANK.filter((q) => q.tier === tier)
    const unseen = shuffleArray(pool.filter((q) => !recentSet.has(q.id)))
    const seen = shuffleArray(pool.filter((q) => recentSet.has(q.id)))

    if (unseen.length < QUESTIONS_PER_TIER) {
      exhaustedAllUnseen = true
    }

    const picked = [...unseen, ...seen].slice(0, QUESTIONS_PER_TIER)
    for (const q of picked) {
      drawn.push(shuffleQuestionOptions(q))
    }
  }

  const drawnIds = drawn.map((q) => q.id)
  if (exhaustedAllUnseen) {
    writeRecentHistory(drawnIds)
  } else {
    writeRecentHistory([...readRecentHistory(), ...drawnIds])
  }

  return drawn
}
