import { defineStore } from 'pinia'
import { ref } from 'vue'
import { srsApi, type LessonProgress, type SrsSummary } from '../api/srs'

export const useSrsStore = defineStore('srs', () => {
  const summary = ref<SrsSummary | null>(null)
  const progressByCourse = ref<Record<number, Record<number, LessonProgress>>>({})

  async function loadSummary() {
    try {
      summary.value = await srsApi.getSummary()
    } catch {
      // Ignore if unauthenticated or offline
    }
  }

  async function loadCourseProgress(courseId: number) {
    try {
      const list = await srsApi.getCourseProgress(courseId)
      const map: Record<number, LessonProgress> = {}
      for (const item of list) {
        map[item.lessonId] = item
      }
      progressByCourse.value[courseId] = map
    } catch {
      // Ignore if unauthenticated
    }
  }

  function reset() {
    summary.value = null
    progressByCourse.value = {}
  }

  return {
    summary,
    progressByCourse,
    loadSummary,
    loadCourseProgress,
    reset,
  }
})
