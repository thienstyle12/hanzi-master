<script setup lang="ts">
import {
  BookPlus,
  CheckCircle2,
  Download,
  FileSpreadsheet,
  Layers,
  Plus,
  Trash2,
  Upload,
} from 'lucide-vue-next'
import { computed, onMounted, ref, watch } from 'vue'
import { adminApi, type ImportResult } from '../api/admin'
import { curriculumApi, type HanziCharacter, type LessonDetail, type LessonType } from '../api/curriculum'
import { useCurriculumStore } from '../stores/curriculum'

const curriculumStore = useCurriculumStore()
const activeTab = ref<'import' | 'manage' | 'hanzi'>('import')

const statusBanner = ref<{ type: 'ok' | 'err'; text: string } | null>(null)

// Tab 1: Import
const selectedFile = ref<File | null>(null)
const importing = ref(false)
const importResult = ref<ImportResult | null>(null)

function onFileChange(event: Event) {
  const input = event.target as HTMLInputElement
  selectedFile.value = input.files?.[0] ?? null
}

async function handleDownloadTemplate() {
  statusBanner.value = null
  try {
    await adminApi.downloadTemplate()
  } catch (err) {
    statusBanner.value = {
      type: 'err',
      text: err instanceof Error ? err.message : 'Không tải được file mẫu',
    }
  }
}

async function handleImportUpload() {
  if (!selectedFile.value) return
  importing.value = true
  statusBanner.value = null
  try {
    importResult.value = await adminApi.importCurriculum(selectedFile.value)
    await curriculumStore.loadCoursesAndFirstLessons()
    statusBanner.value = {
      type: 'ok',
      text: `Đã xử lý ${importResult.value.rowsProcessed} dòng dữ liệu.`,
    }
  } catch (err) {
    statusBanner.value = {
      type: 'err',
      text: err instanceof Error ? err.message : 'Import thất bại',
    }
  } finally {
    importing.value = false
  }
}

// Tab 2 & 3 shared selection
const selectedCourseId = ref<number | null>(null)
const selectedLessonId = ref<number | null>(null)
const selectedLessonDetail = ref<LessonDetail | null>(null)

const lessonsInSelectedCourse = computed(() =>
  selectedCourseId.value ? curriculumStore.lessonsByCourse[selectedCourseId.value] || [] : [],
)

async function refreshCoursesAndSelection() {
  await curriculumStore.loadCoursesAndFirstLessons()
  if (!selectedCourseId.value && curriculumStore.courses.length > 0) {
    selectedCourseId.value = curriculumStore.courses[0].id
  }
  if (selectedLessonId.value) {
    await loadSelectedLessonDetail()
  }
}

async function loadSelectedLessonDetail() {
  if (!selectedLessonId.value) {
    selectedLessonDetail.value = null
    return
  }
  try {
    selectedLessonDetail.value = await curriculumApi.getLessonDetail(selectedLessonId.value)
  } catch {
    selectedLessonDetail.value = null
  }
}

watch(selectedCourseId, () => {
  const list = lessonsInSelectedCourse.value
  selectedLessonId.value = list.length > 0 ? list[0].id : null
})

watch(selectedLessonId, loadSelectedLessonDetail)

// Course / Lesson / Vocab / Grammar forms
const newCourse = ref({ code: '', title: '', description: '', orderIndex: 2 })
const newLesson = ref<{
  lessonNumber: number
  orderIndex: number
  title: string
  lessonType: LessonType
  summary: string
}>({
  lessonNumber: 7,
  orderIndex: 7,
  title: '',
  lessonType: 'STANDARD',
  summary: '',
})

const newVocab = ref({
  simplified: '',
  pinyin: '',
  partOfSpeech: '',
  meaningVi: '',
  exampleSentenceZh: '',
  exampleSentencePinyin: '',
  exampleSentenceVi: '',
})

const newGrammar = ref({
  title: '',
  pattern: '',
  explanationVi: '',
  exampleZh: '',
  examplePinyin: '',
  exampleVi: '',
})

async function handleCreateCourse() {
  statusBanner.value = null
  try {
    const created = await adminApi.createCourse(newCourse.value)
    newCourse.value = { code: '', title: '', description: '', orderIndex: created.orderIndex + 1 }
    await refreshCoursesAndSelection()
    selectedCourseId.value = created.id
    statusBanner.value = { type: 'ok', text: `Đã tạo khóa học ${created.code}` }
  } catch (err) {
    statusBanner.value = { type: 'err', text: err instanceof Error ? err.message : 'Lỗi tạo khóa học' }
  }
}

async function handleCreateLesson() {
  if (!selectedCourseId.value) return
  statusBanner.value = null
  try {
    const created = await adminApi.createLesson(selectedCourseId.value, newLesson.value)
    newLesson.value = {
      lessonNumber: created.lessonNumber + 1,
      orderIndex: created.orderIndex + 1,
      title: '',
      lessonType: 'STANDARD',
      summary: '',
    }
    await refreshCoursesAndSelection()
    selectedLessonId.value = created.id
    statusBanner.value = { type: 'ok', text: `Đã thêm Bài ${created.lessonNumber}: ${created.title}` }
  } catch (err) {
    statusBanner.value = { type: 'err', text: err instanceof Error ? err.message : 'Lỗi tạo bài học' }
  }
}

async function handleDeleteLesson(lessonId: number) {
  statusBanner.value = null
  try {
    await adminApi.deleteLesson(lessonId)
    if (selectedLessonId.value === lessonId) {
      selectedLessonId.value = null
    }
    await refreshCoursesAndSelection()
    statusBanner.value = { type: 'ok', text: 'Đã xóa bài học' }
  } catch (err) {
    statusBanner.value = { type: 'err', text: err instanceof Error ? err.message : 'Lỗi xóa bài học' }
  }
}

async function handleAddVocab() {
  if (!selectedLessonId.value) return
  statusBanner.value = null
  try {
    await adminApi.addVocabulary(selectedLessonId.value, newVocab.value)
    newVocab.value = {
      simplified: '',
      pinyin: '',
      partOfSpeech: '',
      meaningVi: '',
      exampleSentenceZh: '',
      exampleSentencePinyin: '',
      exampleSentenceVi: '',
    }
    await refreshCoursesAndSelection()
    statusBanner.value = { type: 'ok', text: 'Đã thêm từ vựng và tự động liên kết chữ Hán đơn' }
  } catch (err) {
    statusBanner.value = { type: 'err', text: err instanceof Error ? err.message : 'Lỗi thêm từ vựng' }
  }
}

async function handleDeleteVocab(vocabId: number) {
  statusBanner.value = null
  try {
    await adminApi.deleteVocabulary(vocabId)
    await refreshCoursesAndSelection()
    statusBanner.value = { type: 'ok', text: 'Đã xóa từ vựng' }
  } catch (err) {
    statusBanner.value = { type: 'err', text: err instanceof Error ? err.message : 'Lỗi xóa từ vựng' }
  }
}

async function handleAddGrammar() {
  if (!selectedLessonId.value) return
  statusBanner.value = null
  try {
    const examples = newGrammar.value.exampleZh.trim()
      ? [
          {
            zh: newGrammar.value.exampleZh.trim(),
            pinyin: newGrammar.value.examplePinyin.trim(),
            vi: newGrammar.value.exampleVi.trim(),
          },
        ]
      : []
    await adminApi.addGrammarPoint(selectedLessonId.value, {
      title: newGrammar.value.title,
      pattern: newGrammar.value.pattern,
      explanationVi: newGrammar.value.explanationVi,
      examples,
    })
    newGrammar.value = { title: '', pattern: '', explanationVi: '', exampleZh: '', examplePinyin: '', exampleVi: '' }
    await loadSelectedLessonDetail()
    statusBanner.value = { type: 'ok', text: 'Đã thêm điểm ngữ pháp' }
  } catch (err) {
    statusBanner.value = { type: 'err', text: err instanceof Error ? err.message : 'Lỗi thêm ngữ pháp' }
  }
}

async function handleDeleteGrammar(grammarId: number) {
  statusBanner.value = null
  try {
    await adminApi.deleteGrammarPoint(grammarId)
    await loadSelectedLessonDetail()
    statusBanner.value = { type: 'ok', text: 'Đã xóa điểm ngữ pháp' }
  } catch (err) {
    statusBanner.value = { type: 'err', text: err instanceof Error ? err.message : 'Lỗi xóa ngữ pháp' }
  }
}

// Tab 3: Hanzi editor
const editingHanzi = ref<HanziCharacter | null>(null)
const hanziForm = ref({
  pinyinDefault: '',
  radical: '',
  strokeCount: 1,
  decomposition: '',
  meaningVi: '',
  mnemonicVi: '',
  confusableText: '',
})

function startEditHanzi(ch: HanziCharacter) {
  editingHanzi.value = ch
  hanziForm.value = {
    pinyinDefault: ch.pinyinDefault,
    radical: ch.radical || '',
    strokeCount: ch.strokeCount ?? 1,
    decomposition: ch.decomposition || '',
    meaningVi: ch.meaningVi,
    mnemonicVi: ch.mnemonicVi || '',
    confusableText: (ch.confusableChars || []).join(', '),
  }
}

async function handleSaveHanzi() {
  if (!editingHanzi.value) return
  statusBanner.value = null
  try {
    const confusableChars = hanziForm.value.confusableText
      .split(/[,，\s]+/)
      .map((s) => s.trim())
      .filter(Boolean)
    await adminApi.updateHanzi(editingHanzi.value.charValue, {
      pinyinDefault: hanziForm.value.pinyinDefault,
      radical: hanziForm.value.radical || null,
      strokeCount: hanziForm.value.strokeCount || null,
      decomposition: hanziForm.value.decomposition || null,
      meaningVi: hanziForm.value.meaningVi,
      mnemonicVi: hanziForm.value.mnemonicVi || null,
      confusableChars,
    })
    editingHanzi.value = null
    await loadSelectedLessonDetail()
    statusBanner.value = { type: 'ok', text: 'Đã cập nhật thông tin chữ Hán' }
  } catch (err) {
    statusBanner.value = { type: 'err', text: err instanceof Error ? err.message : 'Lỗi cập nhật chữ Hán' }
  }
}

onMounted(refreshCoursesAndSelection)
</script>

<template>
  <div class="space-y-6">
    <section class="rounded-2xl border border-stone-200 bg-white p-5 shadow-xs">
      <h1 class="text-xl font-bold text-stone-900">Trang quản trị giáo trình (Admin)</h1>
      <p class="mt-1 text-sm text-stone-600">
        Import hàng loạt bài học &amp; từ vựng từ CSV/Excel hoặc chỉnh sửa trực tiếp từng chữ Hán, bộ thủ, mẹo nhớ.
      </p>

      <div class="holyy-tab-bar mt-4">
        <button
          type="button"
          @click="activeTab = 'import'"
          class="holyy-tab text-sm"
          :class="{ 'holyy-tab--active': activeTab === 'import' }"
        >
          <FileSpreadsheet class="h-4 w-4" />
          Import CSV / Excel
        </button>
        <button
          type="button"
          @click="activeTab = 'manage'"
          class="holyy-tab text-sm"
          :class="{ 'holyy-tab--active': activeTab === 'manage' }"
        >
          <BookPlus class="h-4 w-4" />
          Bài học &amp; Từ vựng
        </button>
        <button
          type="button"
          @click="activeTab = 'hanzi'"
          class="holyy-tab text-sm"
          :class="{ 'holyy-tab--active': activeTab === 'hanzi' }"
        >
          <Layers class="h-4 w-4" />
          Chỉnh sửa Chữ Hán
        </button>
      </div>
    </section>

    <div
      v-if="statusBanner"
      class="rounded-xl border px-4 py-3 text-sm font-medium"
      :class="
        statusBanner.type === 'ok'
          ? 'border-emerald-200 bg-emerald-50 text-emerald-800'
          : 'border-rose-200 bg-rose-50 text-rose-800'
      "
    >
      {{ statusBanner.text }}
    </div>

    <!-- Tab 1: Import CSV / Excel -->
    <section v-if="activeTab === 'import'" class="space-y-4">
      <div class="rounded-2xl border border-stone-200 bg-white p-5 shadow-xs space-y-4">
        <div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h2 class="text-base font-bold text-stone-900">Tải lên file .csv hoặc .xlsx</h2>
            <p class="mt-0.5 text-xs text-stone-500">
              Cột bắt buộc: <code>course_code, lesson_number, lesson_title, lesson_type, simplified, pinyin, meaning_vi</code>.
              Hệ thống tự động tách từ thành chữ Hán đơn mới.
            </p>
          </div>
          <button
            type="button"
            @click="handleDownloadTemplate"
            class="holyy-btn holyy-btn-secondary px-3.5 py-2 text-xs"
          >
            <Download class="h-4 w-4 text-rose-600" />
            Tải file CSV mẫu
          </button>
        </div>

        <div class="flex flex-col gap-3 rounded-xl border-2 border-dashed border-stone-300 bg-stone-50 p-5 sm:flex-row sm:items-center sm:justify-between">
          <input
            type="file"
            accept=".csv,.xlsx"
            @change="onFileChange"
            class="text-sm text-stone-700 file:mr-3 file:rounded-lg file:border-0 file:bg-rose-50 file:px-3 file:py-1.5 file:text-xs file:font-semibold file:text-rose-700 hover:file:bg-rose-100"
          />
          <button
            type="button"
            :disabled="!selectedFile || importing"
            @click="handleImportUpload"
            class="holyy-btn holyy-btn-primary px-4 py-2 text-sm"
          >
            <Upload class="h-4 w-4" />
            {{ importing ? 'Đang import...' : 'Bắt đầu Import' }}
          </button>
        </div>
      </div>

      <div v-if="importResult" class="rounded-2xl border border-stone-200 bg-white p-5 shadow-xs space-y-4">
        <div class="flex items-center gap-2 text-sm font-bold text-emerald-700">
          <CheckCircle2 class="h-5 w-5" />
          Kết quả Import ({{ importResult.rowsProcessed }} dòng)
        </div>
        <div class="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-6 text-center">
          <div class="rounded-xl bg-stone-50 p-3">
            <div class="text-lg font-bold text-stone-900">{{ importResult.coursesCreated }}</div>
            <div class="text-xs text-stone-500">Khóa mới</div>
          </div>
          <div class="rounded-xl bg-stone-50 p-3">
            <div class="text-lg font-bold text-stone-900">{{ importResult.lessonsCreated }}</div>
            <div class="text-xs text-stone-500">Bài học mới</div>
          </div>
          <div class="rounded-xl bg-stone-50 p-3">
            <div class="text-lg font-bold text-stone-900">{{ importResult.lessonsUpdated }}</div>
            <div class="text-xs text-stone-500">Bài cập nhật</div>
          </div>
          <div class="rounded-xl bg-stone-50 p-3">
            <div class="text-lg font-bold text-emerald-700">{{ importResult.vocabCreated }}</div>
            <div class="text-xs text-stone-500">Từ mới</div>
          </div>
          <div class="rounded-xl bg-stone-50 p-3">
            <div class="text-lg font-bold text-amber-700">{{ importResult.vocabUpdated }}</div>
            <div class="text-xs text-stone-500">Từ cập nhật</div>
          </div>
          <div class="rounded-xl bg-stone-50 p-3">
            <div class="text-lg font-bold text-rose-700">{{ importResult.hanziAutoCreated }}</div>
            <div class="text-xs text-stone-500">Chữ Hán tự tạo</div>
          </div>
        </div>

        <div v-if="importResult.errors.length > 0" class="rounded-xl border border-rose-200 bg-rose-50 p-3">
          <p class="text-xs font-bold text-rose-800">Các dòng lỗi ({{ importResult.errors.length }}):</p>
          <ul class="mt-2 space-y-1 text-xs text-rose-700">
            <li v-for="err in importResult.errors" :key="err.rowNumber">
              Dòng {{ err.rowNumber }}: {{ err.message }}
            </li>
          </ul>
        </div>
      </div>
    </section>

    <!-- Tab 2: Manage Courses / Lessons / Vocab / Grammar -->
    <section v-else-if="activeTab === 'manage'" class="space-y-5">
      <div class="grid gap-4 lg:grid-cols-2">
        <!-- Create course -->
        <form @submit.prevent="handleCreateCourse" class="rounded-2xl border border-stone-200 bg-white p-4 shadow-xs space-y-3">
          <h3 class="text-sm font-bold text-stone-900">Tạo khóa học / quyển sách mới</h3>
          <div class="grid grid-cols-2 gap-2">
            <input
              v-model="newCourse.code"
              required
              placeholder="Mã (VD: HANYU_1B)"
              class="rounded-xl border border-stone-300 px-3 py-2 text-xs outline-none focus:border-rose-500"
            />
            <input
              v-model.number="newCourse.orderIndex"
              type="number"
              min="1"
              required
              placeholder="Thứ tự"
              class="rounded-xl border border-stone-300 px-3 py-2 text-xs outline-none focus:border-rose-500"
            />
          </div>
          <input
            v-model="newCourse.title"
            required
            placeholder="Tên khóa học (VD: Giáo trình Hán ngữ 3.0 – Quyển 1 Hạ)"
            class="w-full rounded-xl border border-stone-300 px-3 py-2 text-xs outline-none focus:border-rose-500"
          />
          <button
            type="submit"
            class="holyy-btn holyy-btn-ink px-3.5 py-2 text-xs"
          >
            <Plus class="h-3.5 w-3.5 text-amber-300" />
            Thêm khóa học
          </button>
        </form>

        <!-- Select course & create lesson -->
        <form @submit.prevent="handleCreateLesson" class="rounded-2xl border border-stone-200 bg-white p-4 shadow-xs space-y-3">
          <div class="flex items-center justify-between gap-2">
            <h3 class="text-sm font-bold text-stone-900">Thêm bài học vào khóa</h3>
            <select
              v-model="selectedCourseId"
              class="rounded-lg border border-stone-300 px-2.5 py-1 text-xs font-medium"
            >
              <option v-for="c in curriculumStore.courses" :key="c.id" :value="c.id">
                {{ c.code }} · {{ c.title }}
              </option>
            </select>
          </div>
          <div class="grid grid-cols-3 gap-2">
            <input
              v-model.number="newLesson.lessonNumber"
              type="number"
              min="1"
              required
              placeholder="Bài số"
              class="rounded-xl border border-stone-300 px-3 py-2 text-xs outline-none focus:border-rose-500"
            />
            <input
              v-model.number="newLesson.orderIndex"
              type="number"
              min="1"
              required
              placeholder="Thứ tự"
              class="rounded-xl border border-stone-300 px-3 py-2 text-xs outline-none focus:border-rose-500"
            />
            <select
              v-model="newLesson.lessonType"
              class="rounded-xl border border-stone-300 px-3 py-2 text-xs outline-none focus:border-rose-500"
            >
              <option value="PHONETICS">PHONETICS</option>
              <option value="STANDARD">STANDARD</option>
            </select>
          </div>
          <input
            v-model="newLesson.title"
            required
            placeholder="Tiêu đề bài (VD: 你吃什么 (Bạn ăn gì))"
            class="w-full rounded-xl border border-stone-300 px-3 py-2 text-xs outline-none focus:border-rose-500"
          />
          <button
            type="submit"
            :disabled="!selectedCourseId"
            class="holyy-btn holyy-btn-primary px-3.5 py-2 text-xs"
          >
            <Plus class="h-3.5 w-3.5" />
            Thêm bài học
          </button>
        </form>
      </div>

      <!-- Lesson selector + Vocab/Grammar management -->
      <div class="rounded-2xl border border-stone-200 bg-white p-5 shadow-xs space-y-5">
        <div class="flex flex-wrap items-center justify-between gap-3 border-b border-stone-100 pb-3">
          <div class="flex flex-wrap items-center gap-2">
            <span class="text-sm font-bold text-stone-900">Chọn bài để biên tập:</span>
            <select
              v-model="selectedLessonId"
              class="rounded-xl border border-stone-300 px-3 py-1.5 text-sm font-medium"
            >
              <option v-for="l in lessonsInSelectedCourse" :key="l.id" :value="l.id">
                Bài {{ l.lessonNumber }}: {{ l.title }}
              </option>
            </select>
          </div>
          <button
            v-if="selectedLessonId"
            type="button"
            @click="handleDeleteLesson(selectedLessonId)"
            class="holyy-btn holyy-btn-seal-soft px-3 py-1.5 text-xs"
          >
            <Trash2 class="h-3.5 w-3.5" />
            Xóa bài này
          </button>
        </div>

        <div v-if="selectedLessonDetail" class="grid gap-6 lg:grid-cols-2">
          <!-- Vocab form + list -->
          <div class="space-y-4">
            <h4 class="text-sm font-bold text-stone-900">Từ vựng ({{ selectedLessonDetail.vocabularies.length }})</h4>
            <form @submit.prevent="handleAddVocab" class="space-y-2 rounded-xl bg-stone-50 p-3">
              <div class="grid grid-cols-2 gap-2">
                <input
                  v-model="newVocab.simplified"
                  required
                  placeholder="Chữ Hán (VD: 喝茶)"
                  class="rounded-lg border border-stone-300 bg-white px-2.5 py-1.5 text-xs"
                />
                <input
                  v-model="newVocab.pinyin"
                  required
                  placeholder="Pinyin (VD: hē chá)"
                  class="rounded-lg border border-stone-300 bg-white px-2.5 py-1.5 text-xs"
                />
              </div>
              <div class="grid grid-cols-2 gap-2">
                <input
                  v-model="newVocab.partOfSpeech"
                  placeholder="Từ loại (Động từ...)"
                  class="rounded-lg border border-stone-300 bg-white px-2.5 py-1.5 text-xs"
                />
                <input
                  v-model="newVocab.meaningVi"
                  required
                  placeholder="Nghĩa tiếng Việt"
                  class="rounded-lg border border-stone-300 bg-white px-2.5 py-1.5 text-xs"
                />
              </div>
              <input
                v-model="newVocab.exampleSentenceZh"
                placeholder="Câu ví dụ (chữ Hán)"
                class="w-full rounded-lg border border-stone-300 bg-white px-2.5 py-1.5 text-xs"
              />
              <div class="grid grid-cols-2 gap-2">
                <input
                  v-model="newVocab.exampleSentencePinyin"
                  placeholder="Pinyin câu ví dụ"
                  class="rounded-lg border border-stone-300 bg-white px-2.5 py-1.5 text-xs"
                />
                <input
                  v-model="newVocab.exampleSentenceVi"
                  placeholder="Nghĩa câu ví dụ"
                  class="rounded-lg border border-stone-300 bg-white px-2.5 py-1.5 text-xs"
                />
              </div>
              <button
                type="submit"
                class="holyy-btn holyy-btn-primary px-3.5 py-1.5 text-xs"
              >
                <Plus class="h-3.5 w-3.5" />
                Lưu từ vựng
              </button>
            </form>

            <ul class="divide-y divide-stone-100 rounded-xl border border-stone-200">
              <li
                v-for="v in selectedLessonDetail.vocabularies"
                :key="v.id"
                class="flex items-center justify-between px-3 py-2 text-xs"
              >
                <div>
                  <span class="hanzi-font text-base font-bold text-stone-900">{{ v.simplified }}</span>
                  <span class="ml-2 font-semibold text-rose-600">{{ v.pinyin }}</span>
                  <span class="ml-2 text-stone-600">— {{ v.meaningVi }}</span>
                </div>
                <button
                  type="button"
                  @click="handleDeleteVocab(v.id)"
                  class="holyy-btn-icon-danger p-1.5"
                >
                  <Trash2 class="h-3.5 w-3.5" />
                </button>
              </li>
            </ul>
          </div>

          <!-- Grammar form + list -->
          <div class="space-y-4">
            <h4 class="text-sm font-bold text-stone-900">Ngữ pháp ({{ selectedLessonDetail.grammarPoints.length }})</h4>
            <form @submit.prevent="handleAddGrammar" class="space-y-2 rounded-xl bg-stone-50 p-3">
              <input
                v-model="newGrammar.title"
                required
                placeholder="Tiêu đề điểm ngữ pháp"
                class="w-full rounded-lg border border-stone-300 bg-white px-2.5 py-1.5 text-xs"
              />
              <input
                v-model="newGrammar.pattern"
                required
                placeholder="Cấu trúc (VD: S + 在 + Nơi chốn + V)"
                class="w-full rounded-lg border border-stone-300 bg-white px-2.5 py-1.5 text-xs"
              />
              <textarea
                v-model="newGrammar.explanationVi"
                required
                rows="2"
                placeholder="Giải thích bằng tiếng Việt"
                class="w-full rounded-lg border border-stone-300 bg-white px-2.5 py-1.5 text-xs"
              />
              <div class="grid grid-cols-3 gap-2">
                <input
                  v-model="newGrammar.exampleZh"
                  placeholder="Ví dụ (Hán)"
                  class="rounded-lg border border-stone-300 bg-white px-2 py-1.5 text-xs"
                />
                <input
                  v-model="newGrammar.examplePinyin"
                  placeholder="Pinyin"
                  class="rounded-lg border border-stone-300 bg-white px-2 py-1.5 text-xs"
                />
                <input
                  v-model="newGrammar.exampleVi"
                  placeholder="Nghĩa Việt"
                  class="rounded-lg border border-stone-300 bg-white px-2 py-1.5 text-xs"
                />
              </div>
              <button
                type="submit"
                class="holyy-btn holyy-btn-ink px-3.5 py-1.5 text-xs"
              >
                <Plus class="h-3.5 w-3.5 text-amber-300" />
                Thêm ngữ pháp
              </button>
            </form>

            <ul class="divide-y divide-stone-100 rounded-xl border border-stone-200">
              <li
                v-for="gp in selectedLessonDetail.grammarPoints"
                :key="gp.id"
                class="flex items-start justify-between gap-2 px-3 py-2 text-xs"
              >
                <div>
                  <div class="font-bold text-stone-900">{{ gp.title }}</div>
                  <div class="text-rose-700">{{ gp.pattern }}</div>
                </div>
                <button
                  type="button"
                  @click="handleDeleteGrammar(gp.id)"
                  class="holyy-btn-icon-danger p-1.5"
                >
                  <Trash2 class="h-3.5 w-3.5" />
                </button>
              </li>
            </ul>
          </div>
        </div>
      </div>
    </section>

    <!-- Tab 3: Edit Hanzi character details -->
    <section v-else class="space-y-4">
      <div class="rounded-2xl border border-stone-200 bg-white p-5 shadow-xs space-y-4">
        <div class="flex flex-wrap items-center gap-3">
          <span class="text-sm font-bold text-stone-900">Chọn bài học:</span>
          <select
            v-model="selectedCourseId"
            class="rounded-xl border border-stone-300 px-3 py-1.5 text-xs font-medium"
          >
            <option v-for="c in curriculumStore.courses" :key="c.id" :value="c.id">
              {{ c.code }}
            </option>
          </select>
          <select
            v-model="selectedLessonId"
            class="rounded-xl border border-stone-300 px-3 py-1.5 text-xs font-medium"
          >
            <option v-for="l in lessonsInSelectedCourse" :key="l.id" :value="l.id">
              Bài {{ l.lessonNumber }}: {{ l.title }}
            </option>
          </select>
        </div>

        <div v-if="editingHanzi" class="rounded-2xl border border-rose-200 bg-rose-50/40 p-4 space-y-3">
          <div class="flex items-center justify-between">
            <div class="flex items-baseline gap-2">
              <span class="hanzi-font text-3xl font-bold text-stone-900">{{ editingHanzi.charValue }}</span>
              <span class="text-xs font-semibold text-stone-600">Chỉnh sửa thông tin nhớ mặt chữ</span>
            </div>
            <button
              type="button"
              @click="editingHanzi = null"
              class="holyy-btn holyy-btn-ghost px-3 py-1 text-xs"
            >
              Đóng
            </button>
          </div>

          <form @submit.prevent="handleSaveHanzi" class="grid gap-3 sm:grid-cols-2">
            <input
              v-model="hanziForm.pinyinDefault"
              required
              placeholder="Pinyin mặc định"
              class="rounded-xl border border-stone-300 bg-white px-3 py-2 text-xs"
            />
            <input
              v-model="hanziForm.meaningVi"
              required
              placeholder="Nghĩa tiếng Việt"
              class="rounded-xl border border-stone-300 bg-white px-3 py-2 text-xs"
            />
            <input
              v-model="hanziForm.radical"
              placeholder="Bộ thủ (VD: 亻)"
              class="rounded-xl border border-stone-300 bg-white px-3 py-2 text-xs"
            />
            <input
              v-model.number="hanziForm.strokeCount"
              type="number"
              min="1"
              placeholder="Số nét"
              class="rounded-xl border border-stone-300 bg-white px-3 py-2 text-xs"
            />
            <input
              v-model="hanziForm.decomposition"
              placeholder="Chiết tự (VD: ⿰亻尔)"
              class="rounded-xl border border-stone-300 bg-white px-3 py-2 text-xs"
            />
            <input
              v-model="hanziForm.confusableText"
              placeholder="Chữ dễ nhầm, cách nhau dấu phẩy (VD: 太, 天)"
              class="rounded-xl border border-stone-300 bg-white px-3 py-2 text-xs"
            />
            <textarea
              v-model="hanziForm.mnemonicVi"
              rows="2"
              placeholder="Mẹo nhớ mặt chữ bằng tiếng Việt"
              class="sm:col-span-2 rounded-xl border border-stone-300 bg-white px-3 py-2 text-xs"
            />
            <div class="sm:col-span-2 flex justify-end">
              <button
                type="submit"
                class="holyy-btn holyy-btn-primary px-4 py-2 text-xs"
              >
                Lưu thay đổi
              </button>
            </div>
          </form>
        </div>

        <div v-if="selectedLessonDetail" class="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          <button
            v-for="ch in selectedLessonDetail.newHanziCharacters"
            :key="ch.charValue"
            type="button"
            @click="startEditHanzi(ch)"
            class="holyy-choice flex items-center gap-3 p-3 text-left"
          >
            <span class="flex h-12 w-12 items-center justify-center rounded-lg bg-stone-100 hanzi-font text-2xl font-bold text-stone-900">
              {{ ch.charValue }}
            </span>
            <div class="min-w-0 flex-1">
              <div class="text-xs font-bold text-rose-600">{{ ch.pinyinDefault }} · {{ ch.meaningVi }}</div>
              <div class="truncate text-xs text-stone-500">
                Bộ: {{ ch.radical || 'Chưa gán' }} · {{ ch.strokeCount ?? '?' }} nét
              </div>
            </div>
          </button>
        </div>
      </div>
    </section>
  </div>
</template>
