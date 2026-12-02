<template>
  <view class="ys-page">
    <nav-bar title="我的订单" :is-show-back="true" />
    <view class="tabs">
      <view
        v-for="tab in tabs"
        :key="tab.label"
        class="tab"
        :class="{ active: activeTab === tab.value }"
        @tap="changeTab(tab.value)"
      >{{ tab.label }}</view>
    </view>

    <view v-if="loading" class="ys-section state">
      <view class="loading-dot" />
      <text class="ys-muted">正在加载订单</text>
    </view>
    <empty-page
      v-else-if="!list.length"
      text="暂无订单"
      hint="购买服务后，订单会显示在这里"
      action-text="去选服务"
      @action="toService"
    />
    <view v-else class="list">
      <view v-for="item in list" :key="item.id" class="order-card" @tap="toDetail(item)">
        <view class="card-head">
          <view class="order-no">订单号 {{ item.orderNo || item.id }}</view>
          <view class="ys-pill" :class="`ys-pill--${statusTone(item.status)}`">{{ orderStatusText(item.status) }}</view>
        </view>
        <view class="order-body">
          <view class="order-icon">服</view>
          <view class="order-info">
            <view class="order-title">服务订单</view>
            <view class="order-sub">期望服务 {{ formatDateTime(item.expectedServiceTime) }}</view>
          </view>
          <view class="order-amount">¥{{ money(item.totalAmount) }}</view>
        </view>
        <view class="order-foot">
          <text class="order-time">{{ formatDateTime(item.createTime) }}</text>
          <view class="order-actions">
            <view v-if="Number(item.status) === 0" class="btn btn--ghost" @tap.stop="toCancel(item)">取消订单</view>
            <view v-if="Number(item.status) === 0" class="btn btn--primary" @tap.stop="toDetail(item)">去支付</view>
            <view v-else class="btn btn--ghost" @tap.stop="toDetail(item)">查看详情</view>
          </view>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup>
import { ref } from 'vue'
import { onLoad, onPullDownRefresh, onShow } from '@dcloudio/uni-app'
import { getOrderList } from '@/api/order'
import { formatDateTime, money, orderStatusText } from '@/utils/format'

const tabs = [
  { label: '全部', value: '' },
  { label: '待支付', value: 0 },
  { label: '待履约', value: 1 },
  { label: '已完成', value: 4 }
]
const list = ref([])
const loading = ref(true)
const activeTab = ref('')

onLoad((options) => {
  activeTab.value = options?.status !== undefined && options.status !== '' ? Number(options.status) : ''
})

onShow(load)
onPullDownRefresh(async () => {
  await load()
  uni.stopPullDownRefresh()
})

async function load() {
  loading.value = true
  try {
    const params = { pageNum: 1, pageSize: 100 }
    if (activeTab.value !== '') params.status = activeTab.value
    const res = await getOrderList(params)
    const rows = Array.isArray(res.rows) ? res.rows : []
    list.value = activeTab.value === ''
      ? rows
      : rows.filter((item) => Number(item.status) === Number(activeTab.value))
  } catch (e) {
    list.value = []
  } finally {
    loading.value = false
  }
}

function changeTab(value) {
  activeTab.value = value
  load()
}

function statusTone(status) {
  return { 0: 'pending', 1: 'active', 2: 'muted', 3: 'muted', 4: 'success' }[Number(status)] || 'default'
}

function toDetail(item) {
  uni.navigateTo({ url: `/pages/subPages/order/details?id=${item.id}` })
}

function toCancel(item) {
  uni.navigateTo({ url: `/pages/subPages/order/cancel?id=${item.id}` })
}

function toService() {
  uni.reLaunch({ url: '/pages/service/index' })
}
</script>

<style scoped>
.tabs {
  position: sticky; top: 0; z-index: 10;
  padding: 16rpx 24rpx; display: flex; gap: 12rpx; background: var(--ys-bg);
}
.tab {
  flex: 1; height: 62rpx; line-height: 62rpx; text-align: center;
  border-radius: 31rpx; background: #fff; color: var(--ys-text-secondary); font-size: 24rpx;
}
.tab.active { color: #fff; background: var(--ys-primary); font-weight: 700; }
.state { display: flex; align-items: center; gap: 16rpx; }
.loading-dot { width: 16rpx; height: 16rpx; border-radius: 50%; background: var(--ys-primary); }
.list { padding: 4rpx 24rpx 32rpx; }
.order-card { margin-bottom: 18rpx; padding: 24rpx; background: #fff; border-radius: var(--ys-radius-lg); box-shadow: var(--ys-shadow); border: 1rpx solid var(--ys-border); }
.card-head { display: flex; align-items: center; justify-content: space-between; gap: 16rpx; }
.order-no { flex: 1; min-width: 0; color: var(--ys-text-muted); font-size: 22rpx; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.order-body { margin-top: 20rpx; display: flex; align-items: center; }
.order-icon {
  width: 72rpx; height: 72rpx; border-radius: 20rpx;
  background: #e9f5ef; color: #16865a; font-weight: 700;
  display: flex; align-items: center; justify-content: center;
}
.order-info { flex: 1; margin-left: 16rpx; }
.order-title { font-size: 29rpx; font-weight: 700; }
.order-sub { margin-top: 6rpx; color: var(--ys-text-muted); font-size: 22rpx; }
.order-amount { color: var(--ys-primary-dark); font-size: 32rpx; font-weight: 800; }
.order-foot {
  margin-top: 18rpx; padding-top: 16rpx; border-top: 1rpx solid var(--ys-border);
  display: flex; align-items: center; justify-content: space-between; gap: 12rpx;
}
.order-time { color: var(--ys-text-muted); font-size: 21rpx; }
.order-actions { display: flex; gap: 12rpx; }
.btn { height: 56rpx; line-height: 56rpx; padding: 0 20rpx; border-radius: 28rpx; font-size: 22rpx; }
.btn--ghost { color: var(--ys-text-secondary); background: var(--ys-bg); }
.btn--primary { color: #fff; background: var(--ys-primary); }
</style>
