<template>
  <view class="ys-page">
    <nav-bar title="健康趋势" :is-show-back="true" />
    <view class="trend-hero">
      <view class="trend-title">{{ elderName || '家人' }}的健康记录</view>
      <view class="trend-sub">按测量时间展示心率变化与异常提示</view>
      <view class="metric-row">
        <view class="metric-item">
      <view class="metric-value">{{ valueOrDash(latest.heartRate) }}</view>
          <view class="metric-label">心率 次/分</view>
        </view>
        <view class="metric-item">
          <view class="metric-value">{{ pressureText }}</view>
          <view class="metric-label">血压 mmHg</view>
        </view>
      </view>
    </view>

    <view class="ys-section">
      <view class="ys-section-title">最近 20 条记录</view>
      <empty-page v-if="!records.length" text="暂无健康数据" hint="设备上传数据后会显示在这里" />
      <view v-else>
        <view v-for="item in records" :key="item.id" class="record-item">
          <view class="record-dot" :class="{ alert: Number(item.isAlert) === 1 }" />
          <view class="record-copy">
            <view class="record-line">
              <text class="record-heart">{{ valueOrDash(item.heartRate) }} 次/分</text>
              <text class="record-pressure">{{ valueOrDash(item.bloodPressureHigh) }}/{{ valueOrDash(item.bloodPressureLow) }} mmHg</text>
            </view>
            <view class="record-time">{{ formatDateTime(item.measureTime) }}</view>
          </view>
          <view v-if="Number(item.isAlert) === 1" class="alert-tag">异常</view>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup>
import { computed, ref } from 'vue'
import { onLoad } from '@dcloudio/uni-app'
import { getHealthRecords, getHealthSummary } from '@/api/family'
import { formatDateTime } from '@/utils/format'

const records = ref([])
const summary = ref({})
const elderName = ref('')
const elderId = ref('')

const latest = computed(() => summary.value || records.value[0] || {})
const pressureText = computed(() => {
  const item = latest.value
  if (item.bloodPressureHigh == null && item.bloodPressureLow == null) return '--'
  return `${valueOrDash(item.bloodPressureHigh)}/${valueOrDash(item.bloodPressureLow)}`
})

function valueOrDash(value) {
  return value === null || value === undefined || value === '' ? '--' : value
}

onLoad(async (options) => {
  elderId.value = options?.elderId || ''
  elderName.value = options?.name ? decodeURIComponent(options.name) : ''
  if (!elderId.value) return
  try {
    const [summaryRes, recordRes] = await Promise.all([
      getHealthSummary(elderId.value),
      getHealthRecords({ elderId: elderId.value, pageNum: 1, pageSize: 20 })
    ])
    summary.value = summaryRes.data || {}
    records.value = Array.isArray(recordRes.rows) ? recordRes.rows : []
  } catch (e) {
    records.value = []
  }
})
</script>

<style scoped>
.trend-hero {
  padding: 32rpx 28rpx 36rpx;
  background: linear-gradient(135deg, #1b9a67, #0f6b47);
  color: #fff;
}
.trend-title { font-size: 36rpx; font-weight: 800; }
.trend-sub { margin-top: 8rpx; color: rgba(255, 255, 255, 0.8); font-size: 23rpx; }
.metric-row { margin-top: 28rpx; display: flex; gap: 16rpx; }
.metric-item { flex: 1; padding: 20rpx; border-radius: 16rpx; background: rgba(255, 255, 255, 0.15); }
.metric-value { font-size: 40rpx; font-weight: 800; }
.metric-label { margin-top: 6rpx; color: rgba(255, 255, 255, 0.8); font-size: 21rpx; }
.record-item {
  padding: 18rpx 0; border-bottom: 1rpx solid var(--ys-border);
  display: flex; align-items: center; gap: 16rpx;
}
.record-item:last-child { border-bottom: 0; }
.record-dot { width: 14rpx; height: 14rpx; border-radius: 50%; background: #3d6fe8; flex-shrink: 0; }
.record-dot.alert { background: var(--ys-danger); }
.record-copy { flex: 1; min-width: 0; }
.record-line { display: flex; align-items: baseline; gap: 18rpx; }
.record-heart { font-size: 28rpx; font-weight: 700; }
.record-pressure { color: var(--ys-text-secondary); font-size: 23rpx; }
.record-time { margin-top: 6rpx; color: var(--ys-text-muted); font-size: 21rpx; }
.alert-tag { padding: 4rpx 12rpx; border-radius: 999rpx; color: var(--ys-danger); background: var(--ys-danger-soft); font-size: 20rpx; }
</style>
