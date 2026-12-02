export function tostTip(title) {
  uni.showToast({ title: title || '提示', icon: 'none', duration: 1500 })
}

export function decimalsReplenish(value) {
  return Number(value || 0).toFixed(2)
}

export function warnBlank(val) {
  const data = val && val.detail && val.detail.value !== undefined ? val.detail.value : val
  return String(data || '').replace(/\s/g, '')
}

export function formatDateTime(value, withSeconds = false) {
  if (!value) return '--'
  const text = String(value).replace('T', ' ').replace(/\.\d+$/, '')
  return withSeconds ? text.slice(0, 19) : text.slice(0, 16)
}

export function formatDate(value) {
  if (!value) return '--'
  return String(value).replace('T', ' ').slice(0, 10)
}

export function money(value) {
  return Number(value || 0).toFixed(2)
}

export function statusTone(status) {
  const n = Number(status)
  if (n === 0) return 'pending'
  if (n === 1) return 'active'
  if (n === 2 || n === 3) return 'muted'
  if (n === 4) return 'success'
  return 'default'
}
