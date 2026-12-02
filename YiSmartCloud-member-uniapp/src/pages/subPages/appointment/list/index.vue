<template>
  <view class="ys-page">
    <nav-bar title="我的预约" :is-show-back="true" />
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
      <text class="ys-muted">正在加载预约记录</text>
    </view>
    <empty-page
      v-else-if="!list.length"
      text="暂无预约记录"
      hint="可以预约参观机构或探访家人"
      action-text="去预约"
      @action="toCreate"
    />
    <view v-else class="list">
      <view v-for="item in list" :key="item.id" class="card">
        <view class="card-head">
          <view class="card-type" :class="item.type === 1 ? 'type-visit' : 'type-tour'">
            {{ item.type === 1 ? '探访预约' : '参观预约' }}
          </view>
          <view class="ys-pill" :class="`ys-pill--${statusTone(item.status)}`">{{ reservationStatusText(item.status) }}</view>
        </view>
        <view class="card-title">{{ formatDateTime(item.time) }}</view>
        <view class="card-row"><text>预约人</text><text>{{ item.name || '--' }}</text></view>
        <view class="card-row"><text>手机号</text><text>{{ item.mobile || '--' }}</text></view>
        <view class="card-row"><text>{{ item.type === 1 ? '探访对象' : '同行人数' }}</text><text>{{ item.visitor || '--' }}</text></view>
        <view v-if="item.remark" class="card-remark">{{ item.remark }}</view>
        <view v-if="Number(item.status) === 0" class="card-actions">
          <view class="action danger" @tap="cancel(item)">取消预约</view>
        </view>
      </view>
    </view>
    <confirm-popup ref="confirmRef" @confirm="doCancel" />
  </view>
</template>

<script setup>
import { ref } from 'vue'
import { onShow } from '@dcloudio/uni-app'
import { cancelReservation, getList } from '@/api/appointment'
import { formatDateTime, reservationStatusText } from '@/utils/format'

const tabs = [
  { label: '全部', value: '' },
  { label: '待报道', value: 0 },
  { label: '已完成', value: 1 },
  { label: '已取消', value: 2 }
]
const list = ref([])
const loading = ref(true)
const activeTab = ref('')
const confirmRef = ref(null)
const pending = ref(null)

onShow(load)

async function load() {
  loading.value = true
  try {
    const params = { pageNum: 1, pageSize: 100 }
    if (activeTab.value !== '') params.status = activeTab.value
    const res = await getList(params)
    list.value = Array.isArray(res.rows) ? res.rows : []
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
  return { 0: 'pending', 1: 'success', 2: 'muted', 3: 'muted' }[Number(status)] || 'default'
}

function cancel(item) {
  pending.value = item
  confirmRef.value?.open({ title: '取消预约', content: '确定取消这条预约吗？' })
}

async function doCancel() {
  if (!pending.value) return
  try {
    await cancelReservation(pending.value.id)
    uni.showToast({ title: '已取消', icon: 'none' })
    pending.value = null
    load()
  } catch (e) {
    // request 层已提示
  }
}

function toCreate() {
  uni.navigateTo({ url: '/pages/subPages/appointment/index?type=0' })
}
</script>

<style scoped>
.tabs {
  position: sticky; top: 0; z-index: 10;
  padding: 16rpx 24rpx; display: flex; gap: 12rpx;
  background: var(--ys-bg);
}
.tab {
  flex: 1; height: 62rpx; line-height: 62rpx; text-align: center;
  border-radius: 31rpx; background: #fff; color: var(--ys-text-secondary); font-size: 24rpx;
}
.tab.active { color: #fff; background: var(--ys-primary); font-weight: 700; }
.state { display: flex; align-items: center; gap: 16rpx; }
.loading-dot { width: 16rpx; height: 16rpx; border-radius: 50%; background: var(--ys-primary); }
.list { padding: 4rpx 24rpx 32rpx; }
.card { padding: 24rpx; border-radius: var(--ys-radius-lg); background: #fff; box-shadow: var(--ys-shadow); border: 1rpx solid var(--ys-border); margin-bottom: 18rpx; }
.card-head { display: flex; align-items: center; justify-content: space-between; }
.card-type { font-size: 22rpx; font-weight: 600; padding: 4rpx 14rpx; border-radius: 999rpx; }
.type-visit { color: #3d6fe8; background: #eaf0ff; }
.type-tour { color: #1f9d73; background: #e7f8f1; }
.card-title { margin-top: 18rpx; font-size: 32rpx; font-weight: 700; }
.card-row { margin-top: 12rpx; display: flex; justify-content: space-between; color: var(--ys-text-secondary); font-size: 25rpx; }
.card-row text:last-child { color: var(--ys-text); }
.card-remark { margin-top: 14rpx; padding: 14rpx; border-radius: 12rpx; background: var(--ys-bg); color: var(--ys-text-muted); font-size: 23rpx; }
.card-actions { margin-top: 18rpx; padding-top: 16rpx; border-top: 1rpx solid var(--ys-border); display: flex; justify-content: flex-end; }
.action { height: 58rpx; line-height: 58rpx; padding: 0 24rpx; border-radius: 29rpx; font-size: 23rpx; }
.action.danger { color: var(--ys-danger); background: var(--ys-danger-soft); }
</style>
