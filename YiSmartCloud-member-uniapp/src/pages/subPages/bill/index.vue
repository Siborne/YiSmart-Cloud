<template>
  <view class="ys-page">
    <nav-bar title="我的账单" :is-show-back="true" />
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
      <text class="ys-muted">正在加载账单</text>
    </view>
    <empty-page v-else-if="!list.length" text="暂无账单" hint="账单生成后会显示在这里" />
    <view v-else class="list">
      <view v-for="item in list" :key="item.id" class="bill-card">
        <view class="bill-head">
          <view>
            <view class="bill-type">{{ billTypeText(item.billType) }}</view>
            <view class="bill-month">{{ item.billMonth || '--' }} 账单</view>
          </view>
          <view class="ys-pill" :class="Number(item.payStatus) === 1 ? 'ys-pill--success' : 'ys-pill--pending'">
            {{ billStatusText(item.payStatus) }}
          </view>
        </view>
        <view class="bill-amount">¥{{ money(item.amount) }}</view>
        <view class="bill-meta">
          <text>账单编号 {{ item.id }}</text>
          <text>{{ formatDateTime(item.payTime || item.createTime) }}</text>
        </view>
        <view class="bill-actions">
          <view class="action" @tap="openDetail(item)">查看详情</view>
          <view v-if="Number(item.payStatus) !== 1" class="action action--primary" @tap="pay(item)">立即支付</view>
        </view>
      </view>
    </view>

    <view v-if="detailVisible" class="sheet-mask" @tap="detailVisible = false">
      <view class="sheet" @tap.stop>
        <view class="sheet-title">账单详情</view>
        <view class="ys-row"><text class="ys-row__label">账单编号</text><text class="ys-row__value">{{ detail.id }}</text></view>
        <view class="ys-row"><text class="ys-row__label">账单月份</text><text class="ys-row__value">{{ detail.billMonth || '--' }}</text></view>
        <view class="ys-row"><text class="ys-row__label">费用类型</text><text class="ys-row__value">{{ billTypeText(detail.billType) }}</text></view>
        <view class="ys-row"><text class="ys-row__label">应收金额</text><text class="ys-row__value amount">¥{{ money(detail.amount) }}</text></view>
        <view class="ys-row"><text class="ys-row__label">支付状态</text><text class="ys-row__value">{{ billStatusText(detail.payStatus) }}</text></view>
        <view class="ys-row"><text class="ys-row__label">支付时间</text><text class="ys-row__value">{{ formatDateTime(detail.payTime) }}</text></view>
        <view class="sheet-close" @tap="detailVisible = false">关闭</view>
      </view>
    </view>
  </view>
</template>

<script setup>
import { reactive, ref } from 'vue'
import { onLoad, onPullDownRefresh, onShow } from '@dcloudio/uni-app'
import { billPay, getBillDetail, getBillList } from '@/api/bill'
import { billStatusText, billTypeText, formatDateTime, money } from '@/utils/format'

const tabs = [
  { label: '全部', value: '' },
  { label: '待支付', value: 0 },
  { label: '已支付', value: 1 }
]
const list = ref([])
const loading = ref(true)
const activeTab = ref('')
const elderId = ref('')
const detail = reactive({})
const detailVisible = ref(false)

onLoad((options) => {
  elderId.value = options?.elderId || ''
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
    if (activeTab.value !== '') params.payStatus = activeTab.value
    if (elderId.value) params.elderId = elderId.value
    const res = await getBillList(params)
    let rows = Array.isArray(res.rows) ? res.rows : []
    if (activeTab.value !== '') {
      rows = rows.filter((item) => Number(item.payStatus) === Number(activeTab.value))
    }
    if (elderId.value) {
      rows = rows.filter((item) => Number(item.elderId) === Number(elderId.value))
    }
    list.value = rows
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

async function openDetail(item) {
  try {
    const res = await getBillDetail(item.id)
    Object.assign(detail, res.data || {})
    detailVisible.value = true
  } catch (e) {
    // request 层已提示
  }
}

async function pay(item) {
  uni.showModal({
    title: '确认支付',
    content: `本次需支付 ¥${money(item.amount)}，确认继续吗？`,
    success: async (res) => {
      if (!res.confirm) return
      try {
        await billPay({ id: item.id })
        uni.showToast({ title: '支付成功', icon: 'none' })
        load()
      } catch (e) {
        // request 层已提示
      }
    }
  })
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
.bill-card { margin-bottom: 18rpx; padding: 24rpx; background: #fff; border-radius: var(--ys-radius-lg); box-shadow: var(--ys-shadow); border: 1rpx solid var(--ys-border); }
.bill-head { display: flex; align-items: flex-start; justify-content: space-between; }
.bill-type { font-size: 30rpx; font-weight: 700; }
.bill-month { margin-top: 6rpx; color: var(--ys-text-muted); font-size: 22rpx; }
.bill-amount { margin-top: 18rpx; color: var(--ys-primary-dark); font-size: 46rpx; font-weight: 800; }
.bill-meta { margin-top: 12rpx; display: flex; justify-content: space-between; color: var(--ys-text-muted); font-size: 21rpx; }
.bill-actions { margin-top: 18rpx; padding-top: 16rpx; border-top: 1rpx solid var(--ys-border); display: flex; justify-content: flex-end; gap: 12rpx; }
.action { height: 58rpx; line-height: 58rpx; padding: 0 24rpx; border-radius: 29rpx; background: var(--ys-bg); color: var(--ys-text-secondary); font-size: 23rpx; }
.action--primary { color: #fff; background: var(--ys-primary); }
.amount { color: var(--ys-primary-dark); font-size: 34rpx; font-weight: 800; }
.sheet-mask { position: fixed; inset: 0; background: rgba(0, 0, 0, 0.45); z-index: 300; display: flex; align-items: flex-end; }
.sheet { width: 100%; padding: 32rpx 28rpx calc(24rpx + env(safe-area-inset-bottom)); background: #fff; border-radius: 28rpx 28rpx 0 0; }
.sheet-title { text-align: center; font-size: 32rpx; font-weight: 700; margin-bottom: 12rpx; }
.sheet-close { margin-top: 24rpx; height: 82rpx; line-height: 82rpx; text-align: center; border-radius: 14rpx; background: var(--ys-bg); color: var(--ys-text-secondary); font-size: 27rpx; }
</style>
