<script setup lang="ts">
import { Loader2, LogIn, Sparkles, UserPlus } from 'lucide-vue-next'
import { computed, nextTick, onMounted, ref, watch } from 'vue'
import { RouterLink, useRoute, useRouter } from 'vue-router'
import { authApi } from '../api/auth'
import FoxLogo from '../components/FoxLogo.vue'
import { useAuthStore } from '../stores/auth'
import { loadGoogleIdentityScript } from '../utils/googleIdentity'

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()

const isRegisterMode = computed(() => route.name === 'register')

const email = ref('')
const password = ref('')
const displayName = ref('')
const errorMessage = ref<string | null>(null)

const googleButtonRef = ref<HTMLElement | null>(null)
const googleClientId = ref<string>(
  (import.meta as unknown as { env?: Record<string, string | undefined> }).env?.VITE_GOOGLE_CLIENT_ID || '',
)
const googleSdkReady = ref(false)
const googleSubmitting = ref(false)
const showGoogleSetupHint = ref(false)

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

async function renderGoogleButton() {
  if (!googleClientId.value) return
  try {
    await loadGoogleIdentityScript()
    const gsi = window.google?.accounts?.id
    if (!gsi) return
    gsi.initialize({
      client_id: googleClientId.value,
      callback: handleGoogleCredential,
      auto_select: false,
      cancel_on_tap_outside: true,
    })
    googleSdkReady.value = true
    await nextTick()
    if (googleButtonRef.value) {
      googleButtonRef.value.innerHTML = ''
      gsi.renderButton(googleButtonRef.value, {
        type: 'standard',
        theme: 'outline',
        size: 'large',
        shape: 'pill',
        text: isRegisterMode.value ? 'signup_with' : 'signin_with',
        logo_alignment: 'left',
        width: 340,
        locale: 'vi',
      })
    }
  } catch {
    googleSdkReady.value = false
  }
}

onMounted(async () => {
  try {
    const providers = await authApi.getProviders()
    if (providers.googleEnabled && providers.googleClientId) {
      googleClientId.value = providers.googleClientId
    }
  } catch {
    // Keep optional VITE_GOOGLE_CLIENT_ID fallback
  }
  if (googleClientId.value) {
    await renderGoogleButton()
  }
})

watch(isRegisterMode, async () => {
  errorMessage.value = null
  showGoogleSetupHint.value = false
  if (googleClientId.value) {
    await renderGoogleButton()
  }
})

async function handleSubmit() {
  errorMessage.value = null
  try {
    if (isRegisterMode.value) {
      await auth.register({
        email: email.value,
        password: password.value,
        displayName: displayName.value,
      })
    } else {
      await auth.login({
        email: email.value,
        password: password.value,
      })
    }
    const redirect = typeof route.query.redirect === 'string' ? route.query.redirect : '/'
    await router.push(redirect)
  } catch (err) {
    errorMessage.value = err instanceof Error ? err.message : 'Có lỗi xảy ra, vui lòng thử lại'
  }
}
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
              {{ isRegisterMode ? 'Tạo tài khoản học viên' : 'Đăng nhập tài khoản' }}
            </h1>
            <p class="mt-0.5 text-xs text-amber-100/80">
              {{
                isRegisterMode
                  ? 'Lưu tiến độ nhớ mặt chữ Hán & lịch ôn tập FSRS của riêng bạn'
                  : 'Tiếp tục lộ trình chinh phục HSK 3.0 cùng Holyy'
              }}
            </p>
          </div>
        </div>
      </div>

      <div class="p-6">
        <div class="mb-4 flex items-center gap-1.5 rounded-xl bg-amber-50/90 px-3 py-2 text-[11px] font-medium text-amber-900">
          <Sparkles class="h-3.5 w-3.5 shrink-0 text-amber-600" />
          <span>Đồng bộ chuỗi ngày học, bộ thẻ FSRS và bài chấm viết tay AI.</span>
        </div>

        <!-- Google Sign-In Section -->
        <div class="mb-4 space-y-2.5">
          <div v-if="googleSubmitting" class="flex items-center justify-center gap-2 rounded-full border border-stone-200 bg-stone-50 py-2.5 text-xs font-semibold text-stone-700">
            <Loader2 class="h-4 w-4 animate-spin text-rose-600" />
            <span>Đang xác thực tài khoản Google...</span>
          </div>

          <div
            v-else-if="googleClientId && googleSdkReady"
            ref="googleButtonRef"
            class="flex min-h-[42px] items-center justify-center"
          />

          <button
            v-else
            type="button"
            @click="showGoogleSetupHint = !showGoogleSetupHint"
            class="holyy-btn holyy-btn-secondary w-full rounded-full px-4 py-2.5 text-xs"
          >
            <svg class="h-4 w-4 shrink-0" viewBox="0 0 24 24" aria-hidden="true">
              <path
                fill="#4285F4"
                d="M23.745 12.27c0-.7-.06-1.4-.19-2.07H12v4.51h6.6c-.29 1.52-1.14 2.82-2.4 3.68v3.05h3.88c2.27-2.09 3.665-5.17 3.665-9.17Z"
              />
              <path
                fill="#34A853"
                d="M12 24c3.24 0 5.95-1.08 7.93-2.91l-3.88-3.05c-1.08.72-2.45 1.16-4.05 1.16-3.12 0-5.77-2.11-6.72-4.96H1.29v3.14C3.26 21.3 7.31 24 12 24Z"
              />
              <path
                fill="#FBBC05"
                d="M5.28 14.24c-.24-.72-.38-1.49-.38-2.24s.14-1.52.38-2.24V6.62H1.29C.47 8.24 0 10.06 0 12s.47 3.76 1.29 5.38l3.99-3.14Z"
              />
              <path
                fill="#EA4335"
                d="M12 4.75c1.77 0 3.35.61 4.6 1.8l3.42-3.42C17.95 1.19 15.24 0 12 0 7.31 0 3.26 2.7 1.29 6.62l3.99 3.14c.95-2.85 3.6-4.96 6.72-4.96Z"
              />
            </svg>
            <span>{{ isRegisterMode ? 'Đăng ký bằng Google' : 'Tiếp tục với Google' }}</span>
          </button>

          <div
            v-if="showGoogleSetupHint"
            class="rounded-xl border border-amber-200 bg-amber-50/90 p-3 text-[11px] leading-relaxed text-amber-950"
          >
            <p class="font-bold">Cần cấu hình Google OAuth Client ID để bật nút đăng nhập thật:</p>
            <ol class="mt-1 list-decimal space-y-0.5 pl-4">
              <li>Tạo OAuth Client ID (Web application) trên Google Cloud Console và thêm <code>http://localhost:5173</code> vào Authorized JavaScript origins.</li>
              <li>Chạy backend với biến môi trường <code>$env:GOOGLE_CLIENT_ID="...apps.googleusercontent.com"</code>.</li>
            </ol>
          </div>
        </div>

        <div class="relative my-4 flex items-center">
          <div class="flex-1 border-t border-stone-200" />
          <span class="px-3 text-[11px] font-medium text-stone-400">hoặc dùng Email</span>
          <div class="flex-1 border-t border-stone-200" />
        </div>

        <form @submit.prevent="handleSubmit" class="space-y-4">
          <div v-if="isRegisterMode">
            <label class="block text-xs font-semibold text-stone-700">Tên hiển thị</label>
            <input
              v-model="displayName"
              type="text"
              required
              minlength="2"
              placeholder="Ví dụ: Minh Anh"
              class="mt-1.5 w-full rounded-xl border border-stone-200 bg-white px-3.5 py-2.5 text-sm outline-none transition focus:border-rose-500 focus:ring-2 focus:ring-rose-200"
            />
          </div>

          <div>
            <label class="block text-xs font-semibold text-stone-700">Email</label>
            <input
              v-model="email"
              type="email"
              required
              placeholder="ban@example.com"
              class="mt-1.5 w-full rounded-xl border border-stone-200 bg-white px-3.5 py-2.5 text-sm outline-none transition focus:border-rose-500 focus:ring-2 focus:ring-rose-200"
            />
          </div>

          <div>
            <label class="block text-xs font-semibold text-stone-700">Mật khẩu</label>
            <input
              v-model="password"
              type="password"
              required
              :minlength="isRegisterMode ? 6 : 1"
              placeholder="Tối thiểu 6 ký tự"
              class="mt-1.5 w-full rounded-xl border border-stone-200 bg-white px-3.5 py-2.5 text-sm outline-none transition focus:border-rose-500 focus:ring-2 focus:ring-rose-200"
            />
          </div>

          <div
            v-if="errorMessage"
            class="rounded-xl border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-xs font-medium text-rose-700"
          >
            {{ errorMessage }}
          </div>

          <button
            type="submit"
            :disabled="auth.loading || googleSubmitting"
            class="holyy-btn holyy-btn-primary w-full px-4 py-2.5 text-sm"
          >
            <UserPlus v-if="isRegisterMode" class="h-4 w-4" />
            <LogIn v-else class="h-4 w-4" />
            {{ auth.loading ? 'Đang xử lý...' : isRegisterMode ? 'Đăng ký ngay' : 'Đăng nhập vào Holyy' }}
          </button>
        </form>

        <div class="mt-5 border-t border-stone-100 pt-4 text-center text-xs text-stone-600">
          <template v-if="isRegisterMode">
            Đã có tài khoản?
            <RouterLink to="/login" class="font-bold text-rose-600 hover:underline">
              Đăng nhập ngay
            </RouterLink>
          </template>
          <template v-else>
            Chưa có tài khoản?
            <RouterLink to="/register" class="font-bold text-rose-600 hover:underline">
              Đăng ký miễn phí
            </RouterLink>
          </template>
        </div>
      </div>
    </div>
  </div>
</template>
