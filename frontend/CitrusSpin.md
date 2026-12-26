# Citrus Spin cho Vue 3

Chạy trong thư mục `hanzi-master/frontend` với Node.js và npm. Dự án đã khai báo Vue và lucide-vue-next. Chạy `npm ci` khi cài mới, sau đó chạy `npm run dev`. Dùng `npm run build` để kiểm tra TypeScript và tạo bản phát hành.

## Khi tải dữ liệu

Ví dụ trong một tệp ở `src/views` dùng biến `loading` của trang.

```vue
<script setup lang="ts">
import CitrusSpin from '../components/CitrusSpin.vue'
defineProps<{ loading: boolean }>()
</script>

<template>
  <CitrusSpin v-if="loading" page />
  <slot v-else />
</template>
```

Thuộc tính `page` đặt chiều cao trong khoảng 220–400 px. Nếu bỏ thuộc tính này, thành phần lấp đầy khung cha. Hãy đặt chiều cao hoặc tỷ lệ cho khung cha.

## Khi chờ tải ảnh

Ví dụ này dùng cho một ảnh cố định mỗi lần gắn thành phần. Nếu đổi ảnh, dùng `:key="src"` trên thành phần chứa ví dụ để đặt lại trạng thái. Trong trò bắn cung, lớp chờ cũng đóng khi ảnh lỗi để người chơi tiếp tục dùng sân với màu nền dự phòng.

```vue
<script setup lang="ts">
import { ref } from 'vue'
import CitrusSpin from '../components/CitrusSpin.vue'
defineProps<{ src: string, alt: string }>()
const waiting = ref(true)
</script>

<template>
  <div style="position: relative; width: 100%; max-width: 600px; aspect-ratio: 3/2">
    <img :src="src" :alt="alt" style="width: 100%; height: 100%; object-fit: cover"
      @load="waiting = false" @error="waiting = false" />
    <div v-if="waiting" style="position: absolute; inset: 0">
      <CitrusSpin />
    </div>
  </div>
</template>
```

## Điều khiển

- Mặc định chỉ hiển thị lát cam và dòng chữ trên nền trong suốt. Thêm thuộc tính `controls` để hiện nút. Dùng Tab để chọn nút rồi nhấn Space hoặc Enter để dừng hoặc tiếp tục. Hệ thống bật giảm chuyển động sẽ hiển thị lát cam tĩnh và ẩn nút.
- `v-model:paused` đồng bộ trạng thái với khung cha. Nút điều khiển là tùy chọn.
- `labels` nhận các khóa `text`, `pause`, `resume`. `label` thay riêng dòng chữ. Mặc định dùng tiếng Trung giản thể. Nếu dùng tiếng Việt, đặt thêm `lang="vi"`.
- Mặc định lát cam xoay theo chu kỳ 2,4 giây và các giọt nước chuyển động theo chu kỳ 1,2 giây. Biến CSS `--fg-rate` nhận hệ số tốc độ dương, mặc định là 1.

Bản Vue dựa trên [Citrus Spin của Fragma UI](https://fragmaui.io.vn/components/citrus-spin/) và [mã React](https://github.com/minh-kendo25/Fragma-UI/blob/main/src/pieces/CitrusSpin.tsx), với nhãn tiếng Trung cố định và nút cảm ứng tối thiểu 44 px.
