export function getToken() {
  return uni.getStorageSync('token') || ''
}

export function isLoggedIn() {
  return Boolean(getToken())
}

export function saveLogin(data) {
  if (!data || !data.token) return
  uni.setStorageSync('token', data.token)
  uni.setStorageSync('nickName', data.nickName || '')
}

export function clearLogin() {
  uni.removeStorageSync('token')
  uni.removeStorageSync('nickName')
}

export function currentRoute() {
  const pages = getCurrentPages()
  if (!pages.length) return 'pages/index/index'
  const page = pages[pages.length - 1]
  const query = page.options
    ? Object.entries(page.options)
        .map(([k, v]) => `${k}=${encodeURIComponent(v)}`)
        .join('&')
    : ''
  return `${page.route}${query ? `?${query}` : ''}`
}

export function requireLogin(route) {
  if (isLoggedIn()) return true
  uni.setStorageSync('redirectRoute', route || currentRoute())
  uni.navigateTo({ url: '/pages/login/index' })
  return false
}

export function goAfterLogin() {
  const route = uni.getStorageSync('redirectRoute')
  uni.removeStorageSync('redirectRoute')
  if (route) {
    const url = route.startsWith('/') ? route : `/${route}`
    uni.redirectTo({
      url,
      fail: () => uni.reLaunch({ url: '/pages/index/index' })
    })
    return
  }
  uni.reLaunch({ url: '/pages/index/index' })
}
