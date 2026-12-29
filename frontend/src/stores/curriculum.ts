import { defineStore } from 'pinia'
import { ref } from 'vue'
import {
  curriculumApi,
  type CourseSummary,
  type LessonDetail,
  type LessonSummary,
} from '../api/curriculum'

export const useCurriculumStore = defineStore('curriculum', () => {
  const courses = ref<CourseSummary[]>([])
  const lessonsByCourse = ref<Record<number, LessonSummary[]>>({})
  const currentLesson = ref<LessonDetail | null>(null)
  const loading = ref(false)
  const error = ref<string | null>(null)

  // Default to false ("cai Pinyin") so learners build direct character recognition
  const showPinyin = ref(false)
  const translationHidden = ref(false)
  const shortcutKey = 'holyy_hide_translation'
  try {
    translationHidden.value = localStorage.getItem(shortcutKey) === '1'
  } catch {
    // Keep the default when browser storage is unavailable.
  }

  function setTranslationHidden(hidden: boolean) {
    translationHidden.value = hidden
    try {
      localStorage.setItem(shortcutKey, hidden ? '1' : '0')
    } catch {
      // The preference still applies to the current session.
    }
  }

  function togglePinyin() {
    showPinyin.value = !showPinyin.value
  }

  async function loadCoursesAndFirstLessons() {
    loading.value = true
    error.value = null
    try {
      courses.value = await curriculumApi.getCourses()
      for (const course of courses.value) {
        lessonsByCourse.value[course.id] = await curriculumApi.getLessonsByCourse(course.id)
      }
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'Không thể tải danh sách khóa học'
    } finally {
      loading.value = false
    }
  }

  async function loadLessonDetail(lessonId: number) {
    loading.value = true
    error.value = null
    try {
      currentLesson.value = await curriculumApi.getLessonDetail(lessonId)
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'Không thể tải nội dung bài học'
    } finally {
      loading.value = false
    }
  }

  return {
    courses,
    lessonsByCourse,
    currentLesson,
    loading,
    error,
    showPinyin,
    translationHidden,
    setTranslationHidden,
    togglePinyin,
    loadCoursesAndFirstLessons,
    loadLessonDetail,
  }
})
