export interface ApiResponse<T> {
  success: boolean
  data: T
  message: string | null
}

export const TOKEN_KEYS = {
  access: 'hm_access_token',
  refresh: 'hm_refresh_token',
  user: 'hm_user',
} as const

const API_BASE = (import.meta.env.VITE_API_BASE_URL ?? '').replace(/\/+$/, '')

export function resolveApiUrl(url: string): string {
  if (!url) return url
  if (/^https?:\/\//i.test(url) || url.startsWith('data:') || url.startsWith('blob:')) {
    return url
  }
  const normalized = url.startsWith('/') ? url : `/${url}`
  return API_BASE ? `${API_BASE}${normalized}` : normalized
}

export async function apiFetch<T>(url: string, options: RequestInit = {}): Promise<T> {
  const token = localStorage.getItem(TOKEN_KEYS.access)
  const headers = new Headers(options.headers)

  if (token && !headers.has('Authorization')) {
    headers.set('Authorization', `Bearer ${token}`)
  }

  const isFormData = typeof FormData !== 'undefined' && options.body instanceof FormData
  if (!isFormData && options.body && !headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json')
  }

  const res = await fetch(resolveApiUrl(url), { ...options, headers })
  const rawText = await res.text()

  if (!rawText) {
    throw new Error(`Không nhận được phản hồi từ máy chủ (${res.status})`)
  }

  let payload: ApiResponse<T>
  try {
    payload = JSON.parse(rawText) as ApiResponse<T>
  } catch {
    throw new Error(`Phản hồi không hợp lệ từ máy chủ (${res.status})`)
  }

  if (!res.ok || !payload.success) {
    throw new Error(payload.message || `Lỗi kết nối (${res.status})`)
  }

  return payload.data
}

export async function apiDownload(url: string, fallbackFilename: string): Promise<void> {
  const token = localStorage.getItem(TOKEN_KEYS.access)
  const headers = new Headers()
  if (token) {
    headers.set('Authorization', `Bearer ${token}`)
  }

  const res = await fetch(resolveApiUrl(url), { headers })
  if (!res.ok) {
    throw new Error(`Không thể tải file (${res.status})`)
  }

  const blob = await res.blob()
  const objectUrl = URL.createObjectURL(blob)
  const link = document.createElement('a')
  link.href = objectUrl
  link.download = fallbackFilename
  document.body.appendChild(link)
  link.click()
  link.remove()
  URL.revokeObjectURL(objectUrl)
}
