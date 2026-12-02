<template>
  <view class="ys-page home-page">
    <view class="hero" :style="{ paddingTop: `${statusBarHeight + 8}px` }">
      <view class="hero-top">
        <view>
          <view class="brand">颐智云</view>
          <view class="brand-sub">让每一次照护都被看见</view>
        </view>
        <view class="capsule">
          <view class="capsule-dots"><view class="dot" /><view class="dot" /><view class="dot" /></view>
          <view class="capsule-circle" />
        </view>
      </view>
      <view class="hero-card">
        <view class="hero-copy">
          <view class="hero-title">在院关怀，一站式服务</view>
          <view class="hero-desc">查看家人档案、服务订单、账单与健康数据</view>
        </view>
        <button class="consult-btn" @tap="handlePhone">立即咨询</button>
      </view>
    </view>

    <view class="content">
      <view class="action-grid">
        <view class="action-card action-card--visit" @tap="toAppointment(1)">
          <view class="action-icon">访</view>
          <view class="action-title">探访预约</view>
          <view class="action-sub">预约到院探视</view>
        </view>
        <view class="action-card action-card--tour" @tap="toAppointment(0)">
          <view class="action-icon">参</view>
          <view class="action-title">参观预约</view>
          <view class="action-sub">预约参观机构</view>
        </view>
      </view>

      <view class="quick-card">
        <view v-for="item in quickMenus" :key="item.text" class="quick-item" @tap="item.handler">
          <view class="quick-icon" :class="`quick-icon--${item.tone}`">{{ item.icon }}</view>
          <view class="quick-text">{{ item.text }}</view>
        </view>
      </view>

      <view class="section-head">
        <view>
          <view class="section-title">热门房型</view>
          <view class="section-sub">选择适合家人的居住空间</view>
        </view>
        <view class="section-more" @tap="toService">全部服务 ›</view>
      </view>

      <view v-if="loading" class="state-card">
        <view class="loading-dot" />
        <text class="ys-muted">正在加载房型</text>
      </view>
      <empty-page v-else-if="!rooms.length" text="暂无房型数据" hint="可稍后下拉刷新" />
      <view v-else class="room-list">
        <view v-for="item in rooms" :key="item.id" class="room-card" @tap="toService">
          <view class="room-cover">
            <image src="/static/banner.png" mode="aspectFill" />
            <text class="room-badge">{{ roomTypeText(item.roomType) }}</text>
          </view>
          <view class="room-body">
            <view class="room-name">{{ item.roomNo ? `房间 ${item.roomNo}` : '可预约房型' }}</view>
            <view class="room-desc">{{ item.roomDesc || '当前有可预约床位' }}</view>
            <view class="room-meta">
              <text class="room-price">¥{{ money(item.bedFee) }}</text>
              <text class="room-unit">/月</text>
              <text class="room-link">预约服务 ›</text>
            </view>
          </view>
        </view>
      </view>
    </view>

    <uni-footer page-path="/pages/index/index" />
    <uni-phone ref="phoneRef" />
  </view>
</template>

<script setup>
import { ref } from 'vue'
import { onLoad, onPullDownRefresh, onShow } from '@dcloudio/uni-app'
import { getHotHouse } from '@/api/index'
import { requireLogin } from '@/utils/auth'
import { money } from '@/utils/format'

const rooms = ref([])
const loading = ref(true)
const phoneRef = ref(null)
const statusBarHeight = ref(24)

const quickMenus = [
  { icon: '介', text: '机构介绍', tone: 'blue', handler: toIntroduce },
  { icon: '亲', text: '绑定家人', tone: 'orange', handler: toBinding },
  { icon: '单', text: '我的订单', tone: 'green', handler: toOrder },
  { icon: '账', text: '我的账单', tone: 'purple', handler: toBill }
]

onLoad(() => {
  try {
    statusBarHeight.value = uni.getSystemInfoSync().statusBarHeight || 24
  } catch (e) {
    statusBarHeight.value = 24
  }
})

onShow(fetchRooms)

onPullDownRefresh(async () => {
  await fetchRooms()
  uni.stopPullDownRefresh()
})

async function fetchRooms() {
  loading.value = true
  try {
    const res = await getHotHouse({ status: 1, availableOnly: true })
    rooms.value = Array.isArray(res.data) ? res.data : []
  } catch (e) {
    rooms.value = []
  } finally {
    loading.value = false
  }
}

function roomTypeText(type) {
  return { 1: '单人间', 2: '双人间', 3: '多人间' }[Number(type)] || '房型'
}

function toService() {
  uni.reLaunch({ url: '/pages/service/index' })
}

function toAppointment(type) {
  if (!requireLogin('pages/index/index')) return
  uni.navigateTo({ url: `/pages/subPages/appointment/index?type=${type}` })
}

function toIntroduce() {
  uni.navigateTo({ url: '/pages/subPages/introduce/index' })
}

function toBinding() {
  if (!requireLogin('pages/index/index')) return
  uni.navigateTo({ url: '/pages/family/binding' })
}

function toOrder() {
  if (!requireLogin('pages/index/index')) return
  uni.navigateTo({ url: '/pages/subPages/order/index' })
}

function toBill() {
  if (!requireLogin('pages/index/index')) return
  uni.navigateTo({ url: '/pages/subPages/bill/index' })
}

function handlePhone() {
  phoneRef.value?.popup?.open?.()
}
</script>

<style scoped>
.home-page { background: var(--ys-bg); }
.hero {
  padding-left: 28rpx;
  padding-right: 28rpx;
  padding-bottom: 76rpx;
  background:
    radial-gradient(circle at 88% 12%, rgba(181, 240, 211, 0.3) 0, rgba(181, 240, 211, 0) 34%),
    linear-gradient(145deg, #1b9a67 0%, #137d55 52%, #0c6244 100%);
  border-bottom-left-radius: 40rpx;
  border-bottom-right-radius: 40rpx;
}
.hero-top { height: 84rpx; display: flex; align-items: center; justify-content: space-between; }
.brand { color: #fff; font-size: 34rpx; font-weight: 800; letter-spacing: 2rpx; }
.brand-sub { margin-top: 2rpx; color: rgba(255, 255, 255, 0.78); font-size: 22rpx; }
.capsule {
  width: 112rpx; height: 50rpx; border-radius: 25rpx;
  background: rgba(255, 255, 255, 0.25);
  display: flex; align-items: center; justify-content: space-around;
}
.capsule-dots { display: flex; gap: 5rpx; }
.dot { width: 6rpx; height: 6rpx; border-radius: 50%; background: #fff; }
.capsule-circle { width: 17rpx; height: 17rpx; border: 3rpx solid #fff; border-radius: 50%; }
.hero-card {
  margin-top: 26rpx;
  padding: 26rpx;
  border-radius: 24rpx;
  background: rgba(255, 255, 255, 0.12);
  border: 1rpx solid rgba(255, 255, 255, 0.2);
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 20rpx;
}
.hero-copy { flex: 1; }
.hero-title { color: #fff; font-size: 32rpx; font-weight: 700; }
.hero-desc { margin-top: 10rpx; color: rgba(255, 255, 255, 0.82); font-size: 23rpx; line-height: 1.45; }
.consult-btn {
  flex-shrink: 0;
  margin: 0;
  padding: 0 24rpx;
  height: 60rpx;
  line-height: 60rpx;
  border-radius: 30rpx;
  color: #0f6b47;
  background: #fff;
  font-size: 24rpx;
  font-weight: 700;
}
.content { margin-top: -50rpx; padding: 0 24rpx 140rpx; position: relative; }
.action-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 18rpx; }
.action-card { border-radius: 22rpx; padding: 24rpx; color: #fff; }
.action-card--visit { background: linear-gradient(140deg, #2f9d72, #167a54); }
.action-card--tour { background: linear-gradient(140deg, #79b98f, #4f956b); }
.action-icon {
  width: 52rpx; height: 52rpx; border-radius: 16rpx;
  background: rgba(255, 255, 255, 0.2);
  display: flex; align-items: center; justify-content: center;
  font-size: 24rpx; font-weight: 700;
}
.action-title { margin-top: 18rpx; font-size: 32rpx; font-weight: 700; }
.action-sub { margin-top: 6rpx; color: rgba(255, 255, 255, 0.8); font-size: 22rpx; }
.quick-card {
  margin-top: 20rpx;
  padding: 24rpx 12rpx;
  background: #fff;
  border-radius: 22rpx;
  box-shadow: var(--ys-shadow);
  display: grid;
  grid-template-columns: repeat(4, 1fr);
}
.quick-item { display: flex; flex-direction: column; align-items: center; }
.quick-icon {
  width: 68rpx; height: 68rpx; border-radius: 20rpx;
  display: flex; align-items: center; justify-content: center;
  font-size: 27rpx; font-weight: 700;
}
.quick-icon--blue { color: #2f7d67; background: #e9f5ef; }
.quick-icon--orange { color: #6b8a3e; background: #f1f7e7; }
.quick-icon--green { color: #1f9d73; background: #e7f8f1; }
.quick-icon--purple { color: #477a69; background: #eef4f1; }
.quick-text { margin-top: 10rpx; font-size: 23rpx; color: var(--ys-text-secondary); }
.section-head { margin: 30rpx 4rpx 16rpx; display: flex; align-items: flex-end; justify-content: space-between; }
.section-title { font-size: 32rpx; font-weight: 700; }
.section-sub { margin-top: 6rpx; color: var(--ys-text-muted); font-size: 22rpx; }
.section-more { color: var(--ys-primary); font-size: 23rpx; }
.state-card {
  background: #fff; border-radius: 22rpx; padding: 48rpx;
  display: flex; flex-direction: column; align-items: center; gap: 16rpx;
}
.loading-dot {
  width: 18rpx; height: 18rpx; border-radius: 50%;
  background: var(--ys-primary);
  animation: pulse 0.8s ease-in-out infinite alternate;
}
@keyframes pulse { from { opacity: 0.3; transform: scale(0.8); } to { opacity: 1; transform: scale(1); } }
.room-list { display: flex; flex-direction: column; gap: 18rpx; }
.room-card { display: flex; overflow: hidden; background: #fff; border-radius: var(--ys-radius-lg); box-shadow: var(--ys-shadow); border: 1rpx solid var(--ys-border); }
.room-cover { position: relative; width: 220rpx; height: 190rpx; flex-shrink: 0; }
.room-cover image { width: 100%; height: 100%; }
.room-badge {
  position: absolute; left: 12rpx; top: 12rpx;
  padding: 4rpx 12rpx; border-radius: 999rpx;
  color: #fff; background: rgba(0, 0, 0, 0.4); font-size: 20rpx;
}
.room-body { flex: 1; min-width: 0; padding: 20rpx; display: flex; flex-direction: column; }
.room-name { font-size: 30rpx; font-weight: 700; }
.room-desc {
  margin-top: 8rpx; color: var(--ys-text-muted); font-size: 23rpx;
  overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
}
.room-meta { margin-top: auto; display: flex; align-items: baseline; }
.room-price { color: var(--ys-primary-dark); font-size: 34rpx; font-weight: 700; }
.room-unit { margin-left: 4rpx; color: var(--ys-text-muted); font-size: 22rpx; }
.room-link { margin-left: auto; color: var(--ys-primary); font-size: 22rpx; font-weight: 600; }
</style>
