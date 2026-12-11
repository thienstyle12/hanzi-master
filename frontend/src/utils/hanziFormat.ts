const IDC_LABELS: Record<string, string> = {
  '⿰': 'Trái–Phải',
  '⿱': 'Trên–Dưới',
  '⿲': 'Trái–Giữa–Phải',
  '⿳': 'Trên–Giữa–Dưới',
  '⿴': 'Bao quanh',
  '⿵': 'Khung trên',
  '⿶': 'Khung dưới',
  '⿷': 'Khung trái',
  '⿸': 'Góc trên-trái',
  '⿹': 'Góc trên-phải',
  '⿺': 'Góc trái-dưới',
  '⿻': 'Chồng nét',
}

export function formatDecomposition(raw: string | null | undefined): string | null {
  if (!raw || !raw.trim()) return null
  const chars = Array.from(raw.trim())
  const layoutLabels: string[] = []
  const parts: string[] = []

  for (const ch of chars) {
    if (IDC_LABELS[ch]) {
      if (layoutLabels.length === 0) {
        layoutLabels.push(IDC_LABELS[ch])
      }
    } else if (ch !== ' ') {
      parts.push(ch)
    }
  }

  if (parts.length === 0) return raw
  const joined = parts.join(' + ')
  return layoutLabels.length > 0 ? `${layoutLabels[0]}: ${joined}` : joined
}
