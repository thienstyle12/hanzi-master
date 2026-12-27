<script setup lang="ts">
import { Loader2, Sparkles } from 'lucide-vue-next'
import { onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { authApi } from '../api/auth'
import FoxLogo from '../components/FoxLogo.vue'
import { useAuthStore } from '../stores/auth'
import { loadGoogleIdentityScript } from '../utils/googleIdentity'

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()

const errorMessage = ref<string | null>(null)

const googleButtonRef = ref<HTMLElement | null>(null)
const initializing = ref(true)
const ready = ref(false)
const googleSubmitting = ref(false)

async function handleGoogleCredential(response: { credential?: string }) {
  if (!response?.credential) {
    errorMessage.value = 'Không nhận được mã xác thực từ Google'
    return
  }
  errorMessage.value = null
  googleSubmitting.value = true
  try {
    await auth.loginWithGoogle(response.credential)
    const redirect = typeof route.query.redirect === 'string' ? route.query.redirect : '/'
    await router.push(redirect)
  } catch (err) {
    errorMessage.value =
      err instanceof Error ? err.message : 'Đăng nhập Google thất bại, vui lòng thử lại'
  } finally {
    googleSubmitting.value = false
  }
}

async function initGoogleAuth() {
  initializing.value = true
  errorMessage.value = null
  try {
    const providers = await authApi.getProviders()
    if (!providers.googleEnabled || !providers.googleClientId) {
      errorMessage.value = 'Holyy chưa được cấu hình đăng nhập Google. Vui lòng liên hệ quản trị viên.'
      return
    }
    await loadGoogleIdentityScript()
    const gsi = window.google?.accounts?.id
    const button = googleButtonRef.value
    if (!button) return
    if (!gsi) throw new Error('Google SDK unavailable')
    gsi.initialize({
      client_id: providers.googleClientId,
      callback: handleGoogleCredential,
      auto_select: false,
      cancel_on_tap_outside: true,
    })
    button.replaceChildren()
    gsi.renderButton(button, {
      type: 'standard', theme: 'outline', size: 'large', shape: 'pill',
      text: 'continue_with', logo_alignment: 'left', locale: 'vi',
      width: Math.min(340, button.clientWidth),
    })
    ready.value = true
  } catch {
    errorMessage.value = 'Không thể tải đăng nhập Google. Hãy kiểm tra kết nối và thử lại.'
  } finally {
    initializing.value = false
  }
}

onMounted(initGoogleAuth)
</script>

<template>
  <div class="mx-auto max-w-md py-6">
    <div class="holyy-card overflow-hidden rounded-3xl shadow-sm">
      <div class="holyy-hero px-6 py-6">
        <div
          class="pointer-events-none absolute -right-4 -bottom-6 font-brush text-[110px] leading-none text-white/5 select-none"
          aria-hidden="true"
        >
          狐
        </div>
        <div class="relative z-10 flex items-center gap-4">
          <FoxLogo :size="58" class="holyy-float shrink-0" />
          <div>
            <div class="flex items-center gap-2">
              <span class="text-lg font-extrabold tracking-tight text-white">Holyy</span>
              <span class="holyy-seal h-5 w-5 text-[11px]">狐</span>
            </div>
            <h1 class="mt-0.5 text-base font-bold text-amber-100">
              Đăng nhập bằng Google
            </h1>
            <p class="mt-0.5 text-xs text-amber-100/80">
              Tiếp tục lộ trình chinh phục HSK 3.0 cùng Holyy
            </p>
          </div>
        </div>
      </div>

      <div class="p-6">
        <div class="mb-4 flex items-center gap-1.5 rounded-xl bg-amber-50/90 px-3 py-2 text-[11px] font-medium text-amber-900">
          <Sparkles class="h-3.5 w-3.5 shrink-0 text-amber-600" />
          <span>Đồng bộ chuỗi ngày học, bộ thẻ FSRS và bài chấm viết tay.</span>
        </div>

        <p v-if="initializing || googleSubmitting" role="status" class="flex items-center justify-center gap-2 text-sm">
          <Loader2 class="h-4 w-4 animate-spin" />
          {{ googleSubmitting ? 'Đang xác thực tài khoản…' : 'Đang tải đăng nhập Google…' }}
        </p>
        <div ref="googleButtonRef" v-show="!googleSubmitting" class="flex justify-center" />
        <p v-if="errorMessage" role="alert" class="mt-3 text-center text-sm text-red-700 dark:text-red-300">{{ errorMessage }}</p>
        <button v-if="!ready && !initializing" type="button" class="holyy-btn holyy-btn-primary mt-3 w-full" @click="initGoogleAuth">
          Thử lại
        </button>
        <p class="mt-4 text-center text-xs text-stone-600 dark:text-stone-300">
          Đã học trên Holyy? Hãy chọn tài khoản Google có cùng email để giữ tiến độ.
        </p>
      </div>
    </div>
  </div>
</template>
