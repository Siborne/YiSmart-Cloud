<template>
  <view class="ys-page my-page">
    <view class="profile-hero" :style="{ paddingTop: `${statusBarHeight + 8}px` }">
      <view class="profile-top">
        <view class="profile-title">我的</view>
        <view class="capsule">
          <view class="capsule-dots"><view class="dot" /><view class="dot" /><view class="dot" /></view>
          <view class="capsule-circle" />
        </view>
      </view>
      <view class="profile-row" @tap="handleProfileTap">
        <view class="avatar">{{ loggedIn ? nameInitial(nickName || '我') : '我' }}</view>
        <view class="profile-copy">
          <view class="profile-name">{{ loggedIn ? (nickName || '颐智云用户') : '点击登录' }}</view>
          <view class="profile-sub">{{ loggedIn ? '守护家人，从每一次记录开始' : '登录后查看订单、账单和健康数据' }}</view>
        </view>
        <view v-if="!loggedIn" class="login-pill">登录</view>
      </view>
    </view>

    <view class="content">
      <view class="ys-section order-section">
        <view class="ys-section-title">
          <text>我的订单</text>
          <text class="section-link" @tap="toOrder()">查看全部 ›</text>
        </view>
        <view class="order-grid">
          <view v-for="item in orderMenus" :key="item.status" class="order-item" @tap="toOrder(item.status)">
            <view class="order-icon" :class="`order-icon--${item.tone}`">{{ item.icon }}</view>
            <view class="order-text">{{ item.text }}</view>
          </view>
        </view>
      </view>

      <view class="ys-section menu-section">
        <view v-for="item in menus" :key="item.text" class="menu-item" @tap="item.handler">
          <view class="menu-left">
            <view class="menu-icon" :class="`menu-icon--${item.tone}`">{{ item.icon }}</view>
            <text>{{ item.text }}</text>
          </view>
          <text class="menu-arrow">›</text>
        </view>
      </view>

      <view v-if="loggedIn" class="logout-btn" @tap="confirmLogout">退出登录</view>
    </view>

    <confirm-popup ref="confirmRef" @confirm="logout" />
    <uni-footer page-path="/pages/my/index" />
  </view>
</template>

<script setup>
import { computed, ref } from 'vue'
import { onLoad, onShow } from '@dcloudio/uni-app'
import { clearLogin, getToken, requireLogin } from '@/utils/auth'
import { nameInitial } from '@/utils/format'

const nickName = ref('')
const token = ref('')
const statusBarHeight = ref(24)
const confirmRef = ref(null)
const loggedIn = computed(() => Boolean(token.value))

const orderMenus = [
  { icon: '付', text: '待支付', status: 0, tone: 'orange' },
  { icon: '履', text: '待履约', status: 1, tone: 'blue' },
  { icon: '完', text: '已完成', status: 4, tone: 'green' },
  { icon: '全', text: '全部订单', status: '', tone: 'purple' }
]

const menus = [
  { icon: '约', text: '我的预约', tone: 'blue', handler: toAppointment },
  { icon: '同', text: '我的合同', tone: 'green', handler: toContract },
  { icon: '账', text: '我的账单', tone: 'orange', handler: toBill },
  { icon: '康', text: '健康档案', tone: 'purple', handler: toHealthy }
]

onLoad(() => {
  try {
    statusBarHeight.value = uni.getSystemInfoSync().statusBarHeight || 24
  } catch (e) {
    statusBarHeight.value = 24
  }
})

onShow(() => {
  token.value = getToken()
  nickName.value = uni.getStorageSync('nickName') || ''
})

function handleProfileTap() {
  if (!loggedIn.value) {
    uni.navigateTo({ url: '/pages/login/index' })
  }
}

function toOrder(status = '') {
  if (!requireLogin('pages/my/index')) return
  uni.navigateTo({ url: `/pages/subPages/order/index?status=${status}` })
}

function toAppointment() {
  if (!requireLogin('pages/my/index')) return
  uni.navigateTo({ url: '/pages/subPages/appointment/list/index' })
}

function toContract() {
  if (!requireLogin('pages/my/index')) return
  uni.navigateTo({ url: '/pages/subPages/contract/index' })
}

function toBill() {
  if (!requireLogin('pages/my/index')) return
  uni.navigateTo({ url: '/pages/subPages/bill/index' })
}

function toHealthy() {
  if (!requireLogin('pages/my/index')) return
  uni.navigateTo({ url: '/pages/subPages/healthy/index' })
}

function confirmLogout() {
  confirmRef.value?.open({ title: '退出登录', content: '确定要退出当前账号吗？' })
}

function logout() {
  clearLogin()
  token.value = ''
  nickName.value = ''
  uni.showToast({ title: '已退出登录', icon: 'none' })
  setTimeout(() => uni.reLaunch({ url: '/pages/index/index' }), 300)
}
</script>

<style scoped>
.my-page { background: var(--ys-bg); }
.profile-hero {
  padding-left: 28rpx;
  padding-right: 28rpx;
  padding-bottom: 70rpx;
  background:
    radial-gradient(circle at 92% 8%, rgba(181, 240, 211, 0.26) 0, rgba(181, 240, 211, 0) 34%),
    linear-gradient(145deg, #1b9a67 0%, #137d55 58%, #0c6244 100%);
  border-bottom-left-radius: 40rpx;
  border-bottom-right-radius: 40rpx;
}
.profile-top { height: 76rpx; display: flex; align-items: center; justify-content: space-between; }
.profile-title { color: #fff; font-size: 34rpx; font-weight: 700; }
.capsule {
  width: 112rpx; height: 50rpx; border-radius: 25rpx;
  background: rgba(255, 255, 255, 0.25);
  display: flex; align-items: center; justify-content: space-around;
}
.capsule-dots { display: flex; gap: 5rpx; }
.dot { width: 6rpx; height: 6rpx; border-radius: 50%; background: #fff; }
.capsule-circle { width: 17rpx; height: 17rpx; border: 3rpx solid #fff; border-radius: 50%; }
.profile-row { margin-top: 20rpx; display: flex; align-items: center; }
.avatar {
  width: 96rpx; height: 96rpx; border-radius: 50%;
  border: 4rpx solid rgba(255, 255, 255, 0.75);
  background: rgba(255, 255, 255, 0.24);
  color: #fff; font-size: 40rpx; font-weight: 700;
  display: flex; align-items: center; justify-content: center;
}
.profile-copy { flex: 1; min-width: 0; margin-left: 22rpx; }
.profile-name { color: #fff; font-size: 36rpx; font-weight: 700; }
.profile-sub { margin-top: 8rpx; color: rgba(255, 255, 255, 0.8); font-size: 23rpx; }
.login-pill {
  height: 58rpx; line-height: 58rpx; padding: 0 28rpx;
  border-radius: 29rpx; background: #fff; color: var(--ys-primary-dark);
  font-size: 24rpx; font-weight: 700;
}
.content { margin-top: -40rpx; padding: 0 24rpx 140rpx; position: relative; }
.order-section { margin-top: 0; }
.section-link { color: var(--ys-primary); font-size: 23rpx; font-weight: 400; }
.order-grid { display: grid; grid-template-columns: repeat(4, 1fr); }
.order-item { display: flex; flex-direction: column; align-items: center; }
.order-icon {
  width: 66rpx; height: 66rpx; border-radius: 20rpx;
  display: flex; align-items: center; justify-content: center;
  font-size: 26rpx; font-weight: 700;
}
.order-icon--orange { color: #6b8a3e; background: #f1f7e7; }
.order-icon--blue { color: #2f7d67; background: #e9f5ef; }
.order-icon--green { color: #1f9d73; background: #e7f8f1; }
.order-icon--purple { color: #477a69; background: #eef4f1; }
.order-text { margin-top: 10rpx; font-size: 23rpx; color: var(--ys-text-secondary); }
.menu-section { padding-top: 8rpx; padding-bottom: 8rpx; }
.menu-item {
  min-height: 96rpx; display: flex; align-items: center; justify-content: space-between;
  border-bottom: 1rpx solid var(--ys-border); color: var(--ys-text); font-size: 28rpx;
}
.menu-item:last-child { border-bottom: 0; }
.menu-left { display: flex; align-items: center; gap: 18rpx; }
.menu-icon {
  width: 54rpx; height: 54rpx; border-radius: 16rpx;
  display: flex; align-items: center; justify-content: center;
  font-size: 22rpx; font-weight: 700;
}
.menu-icon--blue { color: #2f7d67; background: #e9f5ef; }
.menu-icon--green { color: #1f9d73; background: #e7f8f1; }
.menu-icon--orange { color: #6b8a3e; background: #f1f7e7; }
.menu-icon--purple { color: #477a69; background: #eef4f1; }
.menu-arrow { color: #c5c5c5; font-size: 34rpx; }
.logout-btn {
  margin: 28rpx 0 0; height: 88rpx; line-height: 88rpx;
  border-radius: 16rpx; text-align: center; color: var(--ys-danger);
  background: #fff; font-size: 28rpx;
}
</style>
