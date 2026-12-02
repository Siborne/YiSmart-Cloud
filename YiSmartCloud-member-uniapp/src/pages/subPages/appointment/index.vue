<template>
  <view class="ys-page ys-page--form">
    <nav-bar :title="pageTitle" :is-show-back="true" />
    <view class="intro">
      <view class="intro-title">{{ type === 1 ? '预约探访在院家人' : '预约参观颐智云' }}</view>
      <view class="intro-sub">{{ type === 1 ? '请提前选择到访时间，到院后出示预约信息' : '我们会安排顾问带您了解机构环境与服务' }}</view>
      <view class="notice-link" @tap="toNotice">预约须知 ›</view>
    </view>

    <view class="ys-section">
      <view class="ys-section-title">到访时间</view>
      <picker mode="date" :value="dateValue" :start="today" @change="onDateChange">
        <view class="date-row">
          <view>
            <view class="date-label">日期</view>
            <view class="date-value">{{ dateLabel }}</view>
          </view>
          <text class="arrow">›</text>
        </view>
      </picker>
      <view class="slot-title">选择时间段</view>
      <view class="slot-grid">
        <view
          v-for="slot in slots"
          :key="slot.value"
          class="slot"
          :class="{ active: selectedSlot === slot.value, disabled: slot.remain <= 0 }"
          @tap="chooseSlot(slot)"
        >
          <view class="slot-time">{{ slot.label }}</view>
          <view class="slot-remain">{{ slot.remain > 0 ? `剩余${slot.remain}` : '已约满' }}</view>
        </view>
      </view>
    </view>

    <view class="ys-section">
      <view class="ys-section-title">预约人信息</view>
      <view class="field">
        <text class="field-label">预约人姓名 <text class="required">*</text></text>
        <input v-model="form.name" class="ys-field" maxlength="10" placeholder="请输入预约人姓名" />
      </view>
      <view class="field">
        <text class="field-label">手机号 <text class="required">*</text></text>
        <input v-model="form.mobile" class="ys-field" type="number" maxlength="11" placeholder="请输入11位手机号" />
      </view>
      <view class="field">
        <text class="field-label">{{ type === 1 ? '探访对象' : '同行人数' }} <text class="required">*</text></text>
        <input
          v-model="form.visitor"
          class="ys-field"
          :maxlength="type === 1 ? 10 : 3"
          :type="type === 1 ? 'text' : 'number'"
          :placeholder="type === 1 ? '请输入被探访家人姓名' : '请输入同行人数'"
        />
      </view>
      <view class="field field--last">
        <text class="field-label">备注</text>
        <textarea v-model="form.remark" class="ys-field-area" maxlength="500" placeholder="可填写特殊需求（选填）" />
      </view>
    </view>

    <view class="ys-bottom-bar">
      <button class="ys-btn-primary" :loading="submitting" @tap="submit">提交预约</button>
    </view>
  </view>
</template>

<script setup>
import { computed, reactive, ref } from 'vue'
import { onLoad } from '@dcloudio/uni-app'
import { addReservation, getSlotList } from '@/api/appointment'
import { requireLogin } from '@/utils/auth'

const type = ref(1)
const submitting = ref(false)
const dateValue = ref('')
const selectedSlot = ref('')
const slots = ref([])
const form = reactive({ name: '', mobile: '', visitor: '', remark: '' })

const pageTitle = computed(() => (type.value === 1 ? '探访预约' : '参观预约'))
const today = computed(() => formatDate(new Date()))
const dateLabel = computed(() => dateValue.value || '请选择日期')

function formatDate(date) {
  const y = date.getFullYear()
  const m = `${date.getMonth() + 1}`.padStart(2, '0')
  const d = `${date.getDate()}`.padStart(2, '0')
  return `${y}-${m}-${d}`
}

onLoad(async (options) => {
  type.value = Number(options?.type) === 0 ? 0 : 1
  dateValue.value = formatDate(new Date())
  await fetchSlots()
})

async function fetchSlots() {
  try {
    const res = await getSlotList({ date: dateValue.value })
    const counts = Array.isArray(res.data) ? res.data : []
    const countMap = new Map(counts.map((item) => [String(item.time || '').slice(0, 5), Number(item.count || 0)]))
    slots.value = buildSlots().map((time) => ({
      value: time,
      label: time,
      remain: countMap.has(time) ? countMap.get(time) : 6
    }))
    selectedSlot.value = ''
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
  dateValue.value = e.detail.value
  fetchSlots()
}

function chooseSlot(slot) {
  if (slot.remain <= 0) {
    uni.showToast({ title: '该时段已约满', icon: 'none' })
    return
  }
  selectedSlot.value = slot.value
}

async function submit() {
  if (!requireLogin(`pages/subPages/appointment/index?type=${type.value}`)) return
  if (!form.name.trim()) return toast('请输入预约人姓名')
  if (!/^1[3-9]\d{9}$/.test(form.mobile)) return toast('请输入正确的手机号')
  if (!form.visitor.trim()) return toast(type.value === 1 ? '请输入探访对象' : '请输入同行人数')
  if (!selectedSlot.value) return toast('请选择到访时间段')
  const time = `${dateValue.value} ${selectedSlot.value}:00`
  if (new Date(time.replace(/-/g, '/')).getTime() <= Date.now()) {
    return toast('预约时间需晚于当前时间')
  }
  submitting.value = true
  try {
    await addReservation({
      type: type.value,
      time,
      name: form.name.trim(),
      mobile: form.mobile,
      visitor: form.visitor.trim(),
      remark: form.remark.trim()
    })
    uni.showToast({ title: '预约成功', icon: 'none' })
    setTimeout(() => uni.redirectTo({ url: '/pages/subPages/appointment/list/index' }), 400)
  } catch (e) {
    // request 层已提示
  } finally {
    submitting.value = false
  }
}

function toast(title) {
  uni.showToast({ title, icon: 'none' })
}

function toNotice() {
  uni.navigateTo({ url: '/pages/subPages/appointment/components/des' })
}
</script>

<style scoped>
.intro { padding: 30rpx 32rpx 8rpx; }
.intro-title { font-size: 36rpx; font-weight: 800; }
.intro-sub { margin-top: 10rpx; color: var(--ys-text-muted); font-size: 24rpx; line-height: 1.6; }
.notice-link { margin-top: 12rpx; color: var(--ys-primary); font-size: 23rpx; }
.date-row {
  min-height: 92rpx; padding: 0 24rpx; border-radius: 14rpx;
  background: var(--ys-bg); display: flex; align-items: center; justify-content: space-between;
}
.date-label { color: var(--ys-text-muted); font-size: 22rpx; }
.date-value { margin-top: 4rpx; font-size: 29rpx; font-weight: 600; }
.arrow { color: #bdbdbd; font-size: 36rpx; }
.slot-title { margin: 24rpx 0 14rpx; color: var(--ys-text-secondary); font-size: 25rpx; }
.slot-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12rpx; }
.slot {
  padding: 12rpx 4rpx; border-radius: 12rpx; text-align: center;
  background: var(--ys-bg); border: 2rpx solid transparent;
}
.slot.active { background: rgba(22, 134, 90, 0.1); border-color: var(--ys-primary); }
.slot.disabled { opacity: 0.45; }
.slot-time { font-size: 24rpx; font-weight: 600; }
.slot-remain { margin-top: 4rpx; font-size: 19rpx; color: var(--ys-text-muted); }
.slot.active .slot-time, .slot.active .slot-remain { color: var(--ys-primary-dark); }
.field { margin-bottom: 24rpx; }
.field--last { margin-bottom: 0; }
.field-label { display: block; margin-bottom: 10rpx; color: var(--ys-text-secondary); font-size: 25rpx; }
.required { color: var(--ys-danger); }
</style>
