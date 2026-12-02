<template>
  <view class="ys-page healthy-page">
    <nav-bar title="健康档案" :is-show-back="true" />
    <view class="elder-tabs" v-if="elders.length > 1">
      <view
        v-for="item in elders"
        :key="item.id"
        class="elder-tab"
        :class="{ active: currentElder?.id === item.id }"
        @tap="selectElder(item)"
      >{{ item.name }}</view>
    </view>

    <view v-if="loading" class="ys-section state">
      <view class="loading-dot" />
      <text class="ys-muted">正在加载健康数据</text>
    </view>
    <empty-page v-else-if="!currentElder" text="暂无家人数据" hint="请先绑定家人后查看健康档案" />
    <template v-else>
      <view class="elder-card">
        <view class="elder-avatar">{{ nameInitial(currentElder.name) }}</view>
        <view class="elder-copy">
          <view class="elder-name">{{ currentElder.name }}</view>
          <view class="elder-meta">{{ currentElder.age ? `${currentElder.age}岁` : '年龄未填' }} · {{ currentElder.status === 1 ? '在院' : '档案' }}</view>
        </view>
      </view>

      <view class="metric-grid">
        <view class="metric-card">
          <view class="metric-icon metric-icon--heart">♥</view>
          <view class="metric-label">最新心率</view>
          <view class="metric-value">{{ valueOrDash(summary.heartRate) }}<text class="metric-unit">次/分</text></view>
        </view>
        <view class="metric-card">
          <view class="metric-icon metric-icon--pressure">压</view>
          <view class="metric-label">最新血压</view>
          <view class="metric-value">{{ pressureText }}</view>
        </view>
      </view>

      <view class="ys-section">
        <view class="ys-section-title">
          <text>最近记录</text>
          <text class="section-link" @tap="toDetail">查看趋势 ›</text>
        </view>
        <empty-page v-if="!records.length" text="暂无健康记录" hint="设备上传数据后会显示在这里" />
        <view v-else>
          <view v-for="item in records.slice(0, 6)" :key="item.id" class="record-row">
            <view class="record-main">
              <view class="record-heart">{{ valueOrDash(item.heartRate) }} <text>次/分</text></view>
              <view class="record-pressure">{{ valueOrDash(item.bloodPressureHigh) }}/{{ valueOrDash(item.bloodPressureLow) }} mmHg</view>
            </view>
            <view class="record-side">
              <view v-if="Number(item.isAlert) === 1" class="alert-tag">异常</view>
              <view class="record-time">{{ formatDateTime(item.measureTime) }}</view>
            </view>
          </view>
        </view>
      </view>
    </template>
  </view>
</template>

<script setup>
import { computed, ref } from 'vue'
import { onLoad, onShow } from '@dcloudio/uni-app'
import { getAllElderList, getHealthRecords, getHealthSummary } from '@/api/family'
import { formatDateTime, nameInitial } from '@/utils/format'

const elders = ref([])
const currentElder = ref(null)
const summary = ref({})
const records = ref([])
const loading = ref(true)

const pressureText = computed(() => {
  if (summary.value.bloodPressureHigh == null && summary.value.bloodPressureLow == null) return '--'
  return `${valueOrDash(summary.value.bloodPressureHigh)}/${valueOrDash(summary.value.bloodPressureLow)}`
})

function valueOrDash(value) {
  return value === null || value === undefined || value === '' ? '--' : value
}

onLoad(async (options) => {
  const elderId = options?.elderId ? Number(options.elderId) : null
  try {
    const res = await getAllElderList({ pageNum: 1, pageSize: 100 })
    elders.value = Array.isArray(res.rows) ? res.rows : []
    currentElder.value = elders.value.find((item) => Number(item.id) === elderId) || elders.value[0] || null
  } catch (e) {
    elders.value = []
  }
  if (currentElder.value) await loadHealth()
  loading.value = false
})

onShow(() => {
  if (!loading.value && currentElder.value) loadHealth()
})

async function selectElder(item) {
  currentElder.value = item
  await loadHealth()
}

async function loadHealth() {
  const elderId = currentElder.value?.id
  if (!elderId) return
  try {
    const [summaryRes, recordRes] = await Promise.all([
      getHealthSummary(elderId),
      getHealthRecords({ elderId, pageNum: 1, pageSize: 20 })
    ])
    summary.value = summaryRes.data || {}
    records.value = Array.isArray(recordRes.rows) ? recordRes.rows : []
  } catch (e) {
    summary.value = {}
    records.value = []
  }
}

function toDetail() {
  uni.navigateTo({
    url: `/pages/subPages/wuDataDetail/index?elderId=${currentElder.value.id}&name=${encodeURIComponent(currentElder.value.name || '')}`
  })
}
</script>

<style scoped>
.healthy-page { padding-bottom: 40rpx; }
.elder-tabs { padding: 16rpx 24rpx 0; display: flex; gap: 12rpx; overflow-x: auto; white-space: nowrap; }
.elder-tab {
  flex-shrink: 0; height: 58rpx; line-height: 58rpx; padding: 0 22rpx;
  border-radius: 29rpx; background: #fff; color: var(--ys-text-secondary); font-size: 23rpx;
}
.elder-tab.active { color: #fff; background: var(--ys-primary); font-weight: 600; }
.state { display: flex; align-items: center; gap: 16rpx; }
.loading-dot { width: 16rpx; height: 16rpx; border-radius: 50%; background: var(--ys-primary); }
.elder-card {
  margin: 20rpx 24rpx 0; padding: 26rpx;
  border-radius: var(--ys-radius-lg); background: linear-gradient(135deg, #eef8f2, #f7fcf9);
  border: 1rpx solid #d9ecdf; display: flex; align-items: center;
}
.elder-avatar {
  width: 88rpx; height: 88rpx; border-radius: 50%;
  background: linear-gradient(145deg, #76c79d, #16865a);
  color: #fff; font-size: 34rpx; font-weight: 700;
  display: flex; align-items: center; justify-content: center;
}
.elder-copy { margin-left: 20rpx; }
.elder-name { font-size: 34rpx; font-weight: 800; }
.elder-meta { margin-top: 8rpx; color: #6d8b7d; font-size: 23rpx; }
.metric-grid { padding: 18rpx 24rpx 0; display: grid; grid-template-columns: 1fr 1fr; gap: 16rpx; }
.metric-card { padding: 24rpx; border-radius: 20rpx; background: #fff; box-shadow: var(--ys-shadow); }
.metric-icon { width: 54rpx; height: 54rpx; border-radius: 16rpx; display: flex; align-items: center; justify-content: center; font-size: 26rpx; font-weight: 700; }
.metric-icon--heart { color: #e5484d; background: #ffebec; }
.metric-icon--pressure { color: #3d6fe8; background: #eaf0ff; }
.metric-label { margin-top: 16rpx; color: var(--ys-text-muted); font-size: 23rpx; }
.metric-value { margin-top: 6rpx; color: var(--ys-text); font-size: 38rpx; font-weight: 800; }
.metric-unit { margin-left: 4rpx; color: var(--ys-text-muted); font-size: 20rpx; font-weight: 400; }
.section-link { color: var(--ys-primary); font-size: 23rpx; font-weight: 400; }
.record-row { padding: 18rpx 0; border-bottom: 1rpx solid var(--ys-border); display: flex; align-items: center; justify-content: space-between; }
.record-row:last-child { border-bottom: 0; }
.record-heart { font-size: 30rpx; font-weight: 700; }
.record-heart text { color: var(--ys-text-muted); font-size: 20rpx; font-weight: 400; }
.record-pressure { margin-top: 6rpx; color: var(--ys-text-secondary); font-size: 22rpx; }
.record-side { text-align: right; }
.alert-tag { display: inline-block; padding: 2rpx 10rpx; border-radius: 999rpx; color: var(--ys-danger); background: var(--ys-danger-soft); font-size: 19rpx; }
.record-time { margin-top: 8rpx; color: var(--ys-text-muted); font-size: 20rpx; }
</style>
