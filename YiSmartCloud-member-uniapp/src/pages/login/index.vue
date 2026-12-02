<template>
  <view class="ys-page login-page">
    <nav-bar title="登录" :is-show-back="true" />
    <view class="login-hero">
      <image class="logo" src="/static/logo.png" mode="widthFix" />
      <view class="title">欢迎回到颐智云</view>
      <view class="subtitle">登录后可查看家人档案、服务订单与健康数据</view>
    </view>

    <view class="ys-section login-card">
      <view class="login-tabs">
        <view class="login-tab" :class="{ active: mode === 'wechat' }" @tap="mode = 'wechat'">微信登录</view>
        <view class="login-tab" :class="{ active: mode === 'phone' }" @tap="mode = 'phone'">手机号登录</view>
      </view>

      <template v-if="mode === 'wechat'">
        <view class="wechat-tip">授权微信手机号后即可快速登录，未注册手机号会自动创建账号。</view>
        <button class="ys-btn-primary wechat-btn" open-type="getPhoneNumber" :loading="wechatLoading" @getphonenumber="handleWechatLogin">
          微信一键登录
        </button>
      </template>

      <template v-else>
        <view class="field">
          <text class="field-label">手机号</text>
          <input v-model="phone" class="ys-field" type="number" maxlength="11" placeholder="请输入11位手机号" />
        </view>
        <view class="field">
          <text class="field-label">昵称（注册时可选）</text>
          <input v-model="nickName" class="ys-field" maxlength="20" placeholder="方便我们称呼您" />
        </view>
        <button class="ys-btn-primary" :loading="loginLoading" @tap="handleBasicLogin">登录</button>
        <button class="ys-btn-outline register-btn" :loading="registerLoading" @tap="handleRegister">注册并登录</button>
      </template>
    </view>

    <view class="agreement">登录即表示同意《颐智云服务条款》和《隐私政策》</view>
  </view>
</template>

<script setup>
import { ref } from 'vue'
import { basicLogin, login, register } from '@/api/login'
import { goAfterLogin, saveLogin } from '@/utils/auth'

const mode = ref('wechat')
const phone = ref('')
const nickName = ref('')
const loginLoading = ref(false)
const registerLoading = ref(false)
const wechatLoading = ref(false)

function normalizedPhone() {
  phone.value = String(phone.value || '').replace(/\D/g, '').slice(0, 11)
  return phone.value
}

function validatePhone() {
  const value = normalizedPhone()
  if (!/^1[3-9]\d{9}$/.test(value)) {
    uni.showToast({ title: '请输入正确的手机号', icon: 'none' })
    return ''
  }
  return value
}

function finishLogin(data, message) {
  if (!data?.token) {
    uni.showToast({ title: '登录响应缺少 token', icon: 'none' })
    return
  }
  saveLogin(data)
  uni.showToast({ title: message, icon: 'none' })
  setTimeout(goAfterLogin, 300)
}

async function handleBasicLogin() {
  const value = validatePhone()
  if (!value) return
  loginLoading.value = true
  try {
    const res = await basicLogin({ phone: value })
    finishLogin(res.data, '登录成功')
  } catch (e) {
    // request 层已提示
  } finally {
    loginLoading.value = false
  }
}

async function handleRegister() {
  const value = validatePhone()
  if (!value) return
  registerLoading.value = true
  try {
    const res = await register({ phone: value, nickName: String(nickName.value || '').trim() })
    finishLogin(res.data, '注册成功')
  } catch (e) {
    // request 层已提示
  } finally {
    registerLoading.value = false
  }
}

function handleWechatLogin(event) {
  const detail = event?.detail || {}
  const errMsg = detail.errMsg || ''
  if (errMsg.indexOf('ok') === -1) {
    uni.showToast({
      title: errMsg.indexOf('deny') !== -1 ? '需要同意授权手机号' : '手机号授权失败',
      icon: 'none'
    })
    return
  }
  const phoneCode = detail.code
  if (!phoneCode) {
    uni.showToast({ title: '未获取到手机号凭证，请在真机重试', icon: 'none' })
    return
  }
  wechatLoading.value = true
  uni.login({
    provider: 'weixin',
    success: async (loginRes) => {
      if (!loginRes.code) {
        uni.showToast({ title: '微信登录失败', icon: 'none' })
        wechatLoading.value = false
        return
      }
      try {
        const res = await login({ code: loginRes.code, phoneCode, nickName: '' })
        finishLogin(res.data, '登录成功')
      } catch (e) {
        // request 层已提示
      } finally {
        wechatLoading.value = false
      }
    },
    fail: () => {
      wechatLoading.value = false
      uni.showToast({ title: '微信登录失败', icon: 'none' })
    }
  })
}
</script>

<style scoped>
.login-page { background: linear-gradient(180deg, #eaf6f0 0%, #f2f6f3 36%, #f2f6f3 100%); }
.login-hero { padding: 36rpx 48rpx 28rpx; text-align: center; }
.logo { width: 160rpx; margin: 0 auto 20rpx; display: block; }
.title { font-size: 40rpx; font-weight: 800; color: var(--ys-text); }
.subtitle { margin-top: 12rpx; color: var(--ys-text-muted); font-size: 24rpx; line-height: 1.5; }
.login-card { padding: 28rpx; }
.login-tabs {
  display: flex; padding: 6rpx; background: var(--ys-bg);
  border-radius: 14rpx; margin-bottom: 28rpx;
}
.login-tab {
  flex: 1; height: 68rpx; line-height: 68rpx; text-align: center;
  color: var(--ys-text-muted); font-size: 26rpx; border-radius: 12rpx;
}
.login-tab.active { color: var(--ys-primary-dark); background: #fff; font-weight: 700; box-shadow: 0 4rpx 12rpx rgba(0, 0, 0, 0.05); }
.wechat-tip {
  padding: 22rpx;
  background: #f1f9f5;
  border: 1rpx solid #d6ecdf;
  border-radius: 14rpx;
  color: #547263;
  font-size: 24rpx;
  line-height: 1.6;
}
.wechat-btn { margin-top: 28rpx; }
.field { margin-bottom: 24rpx; }
.field-label { display: block; margin-bottom: 10rpx; font-size: 25rpx; color: var(--ys-text-secondary); }
.register-btn { margin-top: 18rpx; }
.agreement { padding: 32rpx 48rpx; text-align: center; color: var(--ys-text-muted); font-size: 21rpx; line-height: 1.5; }
</style>
