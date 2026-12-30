import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '../stores/auth'
import AuthView from '../views/AuthView.vue'
import CourseRoadmapView from '../views/CourseRoadmapView.vue'
import LessonDetailView from '../views/LessonDetailView.vue'

const AdminDashboardView = () => import('../views/AdminDashboardView.vue')
const DashboardView = () => import('../views/DashboardView.vue')
const FlashcardReviewView = () => import('../views/FlashcardReviewView.vue')
const HandwritingUploadView = () => import('../views/HandwritingUploadView.vue')
const LessonDrillView = () => import('../views/LessonDrillView.vue')
const PlacementTestView = () => import('../views/PlacementTestView.vue')
const SentencePracticeView = () => import('../views/SentencePracticeView.vue')
const SentenceWriteView = () => import('../views/SentenceWriteView.vue')
const TranslatorView = () => import('../views/TranslatorView.vue')
const MockExamListView = () => import('../views/MockExamListView.vue')
const MockExamTakeView = () => import('../views/MockExamTakeView.vue')
const ArcadeHubView = () => import('../views/ArcadeHubView.vue')
const FishingGameView = () => import('../views/FishingGameView.vue')
const ArcheryGameView = () => import('../views/ArcheryGameView.vue')
const FlightGameView = () => import('../views/FlightGameView.vue')
const ProfileView = () => import('../views/ProfileView.vue')
const BagView = () => import('../views/BagView.vue')
const FriendsView = () => import('../views/FriendsView.vue')
const DungeonView = () => import('../views/DungeonView.vue')
import { usePlacementStore } from '../stores/placement'
import { stopHolyySpeech } from '../utils/speech'

export const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: '/',
      name: 'roadmap',
      component: CourseRoadmapView,
    },
    {
      path: '/lessons/:lessonId',
      name: 'lesson-detail',
      component: LessonDetailView,
      props: (route) => ({ lessonId: Number(route.params.lessonId) }),
    },
    {
      path: '/lessons/:lessonId/flashcards',
      name: 'lesson-flashcards',
      component: FlashcardReviewView,
      props: (route) => ({ lessonId: Number(route.params.lessonId) }),
      meta: { requiresAuth: true },
    },
    {
      path: '/lessons/:lessonId/drill',
      name: 'lesson-drill',
      component: LessonDrillView,
      props: (route) => ({ lessonId: Number(route.params.lessonId) }),
    },
    {
      path: '/lessons/:lessonId/sentence-write',
      name: 'lesson-sentence-write',
      component: SentenceWriteView,
      props: (route) => ({ lessonId: Number(route.params.lessonId) }),
    },
    {
      path: '/lessons/:lessonId/sentences',
      name: 'lesson-sentences',
      component: SentencePracticeView,
      props: (route) => ({ lessonId: Number(route.params.lessonId) }),
    },
    {
      path: '/lessons/:lessonId/handwriting',
      name: 'lesson-handwriting',
      component: HandwritingUploadView,
      props: (route) => ({ lessonId: Number(route.params.lessonId) }),
      meta: { requiresAuth: true },
    },
    {
      path: '/review',
      name: 'review',
      component: FlashcardReviewView,
      meta: { requiresAuth: true },
    },
    {
      path: '/dashboard',
      name: 'dashboard',
      component: DashboardView,
      meta: { requiresAuth: true },
    },
    {
      path: '/placement',
      name: 'placement',
      component: PlacementTestView,
    },
    {
      path: '/translate',
      name: 'translate',
      component: TranslatorView,
    },
    {
      path: '/mock-exams',
      name: 'mock-exams',
      component: MockExamListView,
    },
    {
      path: '/mock-exams/:examId',
      name: 'mock-exam-take',
      component: MockExamTakeView,
      props: (route) => ({ examId: Number(route.params.examId) }),
    },
    {
      path: '/arcade',
      name: 'arcade',
      component: ArcadeHubView,
    },
    {
      path: '/games/fishing',
      name: 'fishing-game',
      component: FishingGameView,
      meta: { requiresAuth: true },
    },
    {
      path: '/games/flight',
      name: 'flight-game',
      component: FlightGameView,
      meta: { requiresAuth: true },
    },
    {
      path: '/games/archery',
      name: 'archery-game',
      component: ArcheryGameView,
      meta: { requiresAuth: true },
    },
    {
      path: '/games/dungeon',
      name: 'dungeon-game',
      component: DungeonView,
      meta: { requiresAuth: true },
    },
    {
      path: '/profile',
      name: 'profile',
      component: ProfileView,
      meta: { requiresAuth: true },
    },
    {
      path: '/bag',
      name: 'bag',
      component: BagView,
      meta: { requiresAuth: true },
    },
    {
      path: '/friends',
      name: 'friends',
      component: FriendsView,
      meta: { requiresAuth: true },
    },
    {
      path: '/login',
      name: 'login',
      component: AuthView,
    },
    {
      path: '/register',
      redirect: { name: 'login' },
    },
    {
      path: '/admin',
      name: 'admin',
      component: AdminDashboardView,
      meta: { requiresAdmin: true },
    },
  ],
})

router.beforeEach((to, from) => {
  if (to.fullPath !== from.fullPath) {
    stopHolyySpeech()
  }

  const auth = useAuthStore()
  const placement = usePlacementStore()

  if (to.name === 'roadmap' && !placement.hasVisitedOnboarding) {
    return { name: 'placement' }
  }

  if (to.meta.requiresAdmin) {
    if (!auth.isAuthenticated) {
      return { name: 'login', query: { redirect: to.fullPath } }
    }
    if (!auth.isAdmin) {
      return { name: 'roadmap' }
    }
  }
  if (to.meta.requiresAuth && !auth.isAuthenticated) {
    return { name: 'login', query: { redirect: to.fullPath } }
  }
  return true
})
