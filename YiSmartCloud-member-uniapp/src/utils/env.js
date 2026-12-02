const configuredBase = typeof __API_BASE__ === 'string' ? __API_BASE__ : ''

export const baseUrl = (configuredBase || 'http://127.0.0.1:8080').replace(/\/+$/, '')

export const notToLoginApiUrl = [
  '/serve/member/user/login',
  '/serve/member/user/basic-login',
  '/serve/member/user/register',
  '/member/room',
  '/member/roomTypes'
]
