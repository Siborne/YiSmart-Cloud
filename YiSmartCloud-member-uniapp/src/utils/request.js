import { baseUrl, notToLoginApiUrl } from './env'

let redirectingToLogin = false

function isLoginUrl(url) {
  return notToLoginApiUrl.some((item) => url === item || url.startsWith(`${item}?`))
}

function redirectToLogin() {
  if (redirectingToLogin) return
  redirectingToLogin = true
  const pages = getCurrentPages()
  const current = pages.length ? pages[pages.length - 1] : null
  const route = current && current.route ? current.route : 'pages/index/index'
  if (route !== 'pages/login/index') {
    uni.setStorageSync('redirectRoute', route)
  }
  setTimeout(() => {
    uni.navigateTo({
      url: '/pages/login/index',
      complete: () => {
        redirectingToLogin = false
      }
    })
  }, 100)
}

export function request({ url = '', params = {}, data, method = 'GET', showError = true }) {
  const token = uni.getStorageSync('token')
  const isNoLoginApi = isLoginUrl(url)
  const header = {
    'Content-Type': 'application/json;charset=UTF-8',
    Accept: 'application/json'
  }
  if (!isNoLoginApi && token) {
    header.Authorization = token.startsWith('Bearer ') ? token : `Bearer ${token}`
  }

  return new Promise((resolve, reject) => {
    uni.request({
      url: baseUrl + url,
      data: data !== undefined ? data : params,
      method,
      header,
      success: (res) => {
        const data = res.data || {}
        if (res.statusCode === 401 || data.code === 401) {
          uni.removeStorageSync('token')
          uni.removeStorageSync('nickName')
          if (!isNoLoginApi) redirectToLogin()
          reject(data)
          return
        }
        if (res.statusCode >= 200 && res.statusCode < 300 && (data.code === 0 || data.code === 200)) {
          resolve(data)
          return
        }
        const message = data.msg || (res.statusCode ? `请求失败(${res.statusCode})` : '请求失败')
        if (showError) {
          uni.showToast({ title: message, icon: 'none' })
        }
        reject({ ...data, msg: message })
      },
      fail: (err) => {
        const message = (err && err.errMsg) || '网络异常'
        if (showError) {
          uni.showToast({ title: '网络异常，请稍后重试', icon: 'none' })
        }
        reject({ msg: message })
      }
    })
  })
}

export function unwrapList(res) {
  if (!res) return []
  if (Array.isArray(res.rows)) return res.rows
  if (Array.isArray(res.data)) return res.data
  if (res.data && Array.isArray(res.data.records)) return res.data.records
  if (Array.isArray(res)) return res
  return []
}

export function unwrapPage(res) {
  const rows = unwrapList(res)
  const total = Number(res && (res.total ?? (res.data && res.data.total))) || rows.length
  return { rows, total }
}
