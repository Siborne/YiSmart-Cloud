<template>
  <view class="ys-page">
    <nav-bar title="选择到访时间" :is-show-back="true" />
    <view class="ys-section">
      <picker mode="date" :value="date" :start="today" @change="onDateChange">
        <view class="date-row">
          <text class="date-label">到访日期</text>
          <view class="date-value">{{ date }} <text class="arrow">›</text></view>
        </view>
      </picker>
      <view class="slot-title">可预约时段</view>
      <empty-page v-if="!slots.length" text="暂无可预约时段" hint="请更换日期后重试" />
      <view v-else class="slot-grid">
        <view
          v-for="slot in slots"
          :key="slot.value"
          class="slot"
          :class="{ active: selected === slot.value, disabled: slot.remain <= 0 }"
          @tap="choose(slot)"
        >
          <view class="slot-time">{{ slot.value }}</view>
          <view class="slot-remain">{{ slot.remain > 0 ? `剩余${slot.remain}` : '已约满' }}</view>
        </view>
      </view>
    </view>
    <view class="ys-bottom-bar">
      <button class="ys-btn-primary" :disabled="!selected" @tap="confirm">确定</button>
    </view>
  </view>
</template>

<script setup>
import { ref } from 'vue'
import { onLoad } from '@dcloudio/uni-app'
import { getSlotList } from '@/api/appointment'

const today = formatDate(new Date())
const date = ref(today)
const slots = ref([])
const selected = ref('')

onLoad((options) => {
  if (options?.date) date.value = options.date
  loadSlots()
})

async function loadSlots() {
  try {
    const res = await getSlotList({ date: date.value })
    const counts = Array.isArray(res.data) ? res.data : []
    const map = new Map(counts.map((item) => [String(item.time || '').slice(0, 5), Number(item.count || 0)]))
    slots.value = buildSlots().map((time) => ({
      value: time,
      remain: map.has(time) ? map.get(time) : 6
    }))
  } catch (e) {
    slots.value = []
  }
}

function buildSlots() {
  const result = []
  for (let hour = 8; hour <= 17; hour += 1) {
    for (const minute of [0, 30]) {
      if (hour === 17 && minute > 0) continue
      result.push(`${`${hour}`.padStart(2, '0')}:${`${minute}`.padStart(2, '0')}`)
    }
  }
  return result
}

function onDateChange(e) {
  date.value = e.detail.value
  selected.value = ''
  loadSlots()
}

function choose(slot) {
  if (slot.remain <= 0) {
    uni.showToast({ title: '该时段已约满', icon: 'none' })
    return
  }
  selected.value = slot.value
}

function confirm() {
  uni.setStorageSync('appointmentSlot', { date: date.value, time: selected.value })
  uni.navigateBack({ delta: 1 })
}

function formatDate(value) {
  const y = value.getFullYear()
  const m = `${value.getMonth() + 1}`.padStart(2, '0')
  const d = `${value.getDate()}`.padStart(2, '0')
  return `${y}-${m}-${d}`
}
</script>

<style scoped>
.date-row { min-height: 88rpx; display: flex; align-items: center; justify-content: space-between; }
.date-label { color: var(--ys-text-secondary); font-size: 26rpx; }
.date-value { color: var(--ys-primary-dark); font-size: 27rpx; font-weight: 600; }
.arrow { color: #bdbdbd; font-size: 34rpx; margin-left: 6rpx; }
.slot-title { margin: 18rpx 0 14rpx; color: var(--ys-text-secondary); font-size: 25rpx; }
.slot-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12rpx; }
.slot { padding: 12rpx 4rpx; border-radius: 12rpx; text-align: center; background: var(--ys-bg); border: 2rpx solid transparent; }
.slot.active { background: rgba(22, 134, 90, 0.1); border-color: var(--ys-primary); }
.slot.disabled { opacity: 0.45; }
.slot-time { font-size: 24rpx; font-weight: 600; }
.slot-remain { margin-top: 4rpx; color: var(--ys-text-muted); font-size: 19rpx; }
.slot.active .slot-time, .slot.active .slot-remain { color: var(--ys-primary-dark); }
</style>
