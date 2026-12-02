<template>
  <view class="ys-page ys-page--form detail-page">
    <nav-bar title="服务详情" :is-show-back="true" />
    <view v-if="loading" class="ys-section state">
      <view class="loading-dot" />
      <text class="ys-muted">正在加载服务详情</text>
    </view>
    <template v-else-if="detail.id">
      <view class="cover">
        <image :src="detail.image || '/static/banner.png'" mode="aspectFill" />
      </view>
      <view class="ys-section intro-card">
        <view class="service-name">{{ detail.name }}</view>
        <view class="service-desc">{{ detail.nursingRequirement || '暂无服务说明' }}</view>
        <view class="price-row">
          <text class="price-symbol">¥</text>
          <text class="price">{{ money(detail.price) }}</text>
          <text class="unit">/{{ detail.unit || '次' }}</text>
        </view>
      </view>

      <view class="ys-section">
        <view class="ys-section-title">预约信息</view>
        <view class="field-row" @tap="openFamilyPicker">
          <view>
            <view class="field-label">服务家人 <text class="required">*</text></view>
            <view class="field-value" :class="{ placeholder: !selectedElder }">
              {{ selectedElder ? selectedElder.name : '请选择服务家人' }}
            </view>
          </view>
          <text class="arrow">›</text>
        </view>
        <view class="field-row" @tap="openTimePicker">
          <view>
            <view class="field-label">期望服务时间 <text class="required">*</text></view>
            <view class="field-value" :class="{ placeholder: !expectTime }">
              {{ expectTime ? formatDateTime(expectTime) : '请选择日期和时间' }}
            </view>
          </view>
          <text class="arrow">›</text>
        </view>
        <view class="field-row field-row--last">
          <view class="field-label">服务数量</view>
          <view class="stepper">
            <view class="stepper-btn" @tap="changeCount(-1)">−</view>
            <view class="stepper-value">{{ count }}</view>
            <view class="stepper-btn" @tap="changeCount(1)">+</view>
          </view>
        </view>
      </view>

      <view class="ys-section">
        <view class="ys-section-title">费用预估</view>
        <view class="ys-row">
          <text class="ys-row__label">服务单价</text>
          <text class="ys-row__value">¥{{ money(detail.price) }} / {{ detail.unit || '次' }}</text>
        </view>
        <view class="ys-row">
          <text class="ys-row__label">服务数量</text>
          <text class="ys-row__value">× {{ count }}</text>
        </view>
        <view class="total-row">
          <text>合计</text>
          <text class="total-price">¥{{ money(total) }}</text>
        </view>
      </view>
    </template>
    <empty-page v-else text="服务项目不存在" hint="请返回服务列表重新选择" />

    <view class="ys-bottom-bar">
      <button class="ys-btn-primary" :disabled="!detail.id" :loading="submitting" @tap="submit">下一步</button>
    </view>

    <view v-if="familyVisible" class="sheet-mask" @tap="familyVisible = false">
      <view class="sheet" @tap.stop>
        <view class="sheet-title">选择服务家人</view>
        <view v-if="!familyList.length" class="sheet-empty">暂无已绑定家人，请先绑定家人</view>
        <view
          v-for="item in familyList"
          :key="item.id"
          class="sheet-item"
          :class="{ active: selectedElder?.id === item.id }"
          @tap="chooseElder(item)"
        >
          <view class="sheet-avatar">{{ nameInitial(item.name) }}</view>
          <view class="sheet-copy">
            <view class="sheet-name">{{ item.name }}</view>
            <view class="sheet-sub">{{ item.age ? `${item.age}岁` : '已绑定家人' }}</view>
          </view>
          <text class="sheet-check">{{ selectedElder?.id === item.id ? '✓' : '' }}</text>
        </view>
        <view class="sheet-cancel" @tap="familyVisible = false">取消</view>
      </view>
    </view>

    <view v-if="timeVisible" class="sheet-mask" @tap="timeVisible = false">
      <view class="sheet" @tap.stop>
        <view class="sheet-title">选择服务时间</view>
        <view class="picker-row">
          <text>日期</text>
          <picker mode="date" :value="dateValue" :start="today" @change="onDateChange">
            <view class="picker-value">{{ dateValue }}</view>
          </picker>
        </view>
        <view class="picker-row">
          <text>时间</text>
          <picker mode="time" :value="timeValue" @change="onTimeChange">
            <view class="picker-value">{{ timeValue }}</view>
          </picker>
        </view>
        <view class="sheet-confirm" @tap="confirmTime">确定</view>
        <view class="sheet-cancel" @tap="timeVisible = false">取消</view>
      </view>
    </view>
  </view>
</template>

<script setup>
import { computed, reactive, ref } from 'vue'
import { onLoad } from '@dcloudio/uni-app'
import { checkServiceOrder, getServiceDetail } from '@/api/service'
import { getAllElderList } from '@/api/family'
import { requireLogin } from '@/utils/auth'
import { formatDateTime, money, nameInitial } from '@/utils/format'

const loading = ref(true)
const submitting = ref(false)
const detail = reactive({})
const familyList = ref([])
const selectedElder = ref(null)
const count = ref(1)
const dateValue = ref('')
const timeValue = ref('09:00')
const expectTime = ref('')
const familyVisible = ref(false)
const timeVisible = ref(false)
const projectId = ref('')

const today = computed(() => formatDate(new Date()))
const total = computed(() => Number(detail.price || 0) * count.value)

function formatDate(date) {
  const y = date.getFullYear()
  const m = `${date.getMonth() + 1}`.padStart(2, '0')
  const d = `${date.getDate()}`.padStart(2, '0')
  return `${y}-${m}-${d}`
}

onLoad(async (options) => {
  projectId.value = options?.id || ''
  const now = new Date()
  dateValue.value = formatDate(now)
  if (!projectId.value) {
    loading.value = false
    return
  }
  try {
    const [detailRes, familyRes] = await Promise.all([
      getServiceDetail(projectId.value),
      getAllElderList({ pageNum: 1, pageSize: 100 })
    ])
    Object.assign(detail, detailRes.data || {})
    familyList.value = Array.isArray(familyRes.rows) ? familyRes.rows : []
    if (familyList.value.length === 1) selectedElder.value = familyList.value[0]
  } catch (e) {
    // request 层已提示
  } finally {
    loading.value = false
  }
})

function openFamilyPicker() {
  if (!requireLogin(`pages/service/details?id=${projectId.value}`)) return
  familyVisible.value = true
}

function chooseElder(item) {
  selectedElder.value = item
  familyVisible.value = false
}

function openTimePicker() {
  if (!requireLogin(`pages/service/details?id=${projectId.value}`)) return
  timeVisible.value = true
}

function onDateChange(e) {
  dateValue.value = e.detail.value
}

function onTimeChange(e) {
  timeValue.value = e.detail.value
}

function confirmTime() {
  expectTime.value = `${dateValue.value} ${timeValue.value}:00`
  timeVisible.value = false
}

function changeCount(delta) {
  count.value = Math.max(1, Math.min(99, count.value + delta))
}

async function submit() {
  if (!selectedElder.value) {
    uni.showToast({ title: '请选择服务家人', icon: 'none' })
    return
  }
  if (!expectTime.value) {
    uni.showToast({ title: '请选择期望服务时间', icon: 'none' })
    return
  }
  if (new Date(expectTime.value.replace(/-/g, '/')).getTime() <= Date.now()) {
    uni.showToast({ title: '服务时间需晚于当前时间', icon: 'none' })
    return
  }
  submitting.value = true
  const payload = {
    projectId: Number(projectId.value),
    elderId: Number(selectedElder.value.id),
    familyMemberId: Number(selectedElder.value.id),
    count: count.value,
    expectedServiceTime: expectTime.value
  }
  try {
    await checkServiceOrder(payload)
    uni.navigateTo({
      url: `/pages/service/orderVerify?data=${encodeURIComponent(JSON.stringify({
        ...payload,
        projectName: detail.name,
        projectImage: detail.image,
        unit: detail.unit,
        price: detail.price,
        elderName: selectedElder.value.name,
        total
      }))}`
    })
  } catch (e) {
    // request 层已提示
  } finally {
    submitting.value = false
  }
}
</script>

<style scoped>
.detail-page { padding-bottom: calc(150rpx + env(safe-area-inset-bottom)); }
.state { display: flex; align-items: center; gap: 16rpx; }
.loading-dot { width: 16rpx; height: 16rpx; border-radius: 50%; background: var(--ys-primary); }
.cover { height: 400rpx; }
.cover image { width: 100%; height: 100%; }
.intro-card { margin-top: -28rpx; position: relative; }
.service-name { font-size: 38rpx; font-weight: 800; }
.service-desc { margin-top: 14rpx; color: var(--ys-text-secondary); font-size: 25rpx; line-height: 1.7; }
.price-row { margin-top: 20rpx; display: flex; align-items: baseline; color: var(--ys-primary-dark); }
.price-symbol { font-size: 26rpx; }
.price { font-size: 52rpx; font-weight: 800; }
.unit { margin-left: 6rpx; color: var(--ys-text-muted); font-size: 23rpx; }
.field-row {
  min-height: 100rpx; display: flex; align-items: center; justify-content: space-between;
  border-bottom: 1rpx solid var(--ys-border);
}
.field-row--last { border-bottom: 0; }
.field-label { color: var(--ys-text-secondary); font-size: 25rpx; }
.field-value { margin-top: 6rpx; font-size: 28rpx; font-weight: 600; }
.field-value.placeholder { color: var(--ys-text-muted); font-weight: 400; }
.required { color: var(--ys-danger); }
.arrow { color: #c2c2c2; font-size: 36rpx; }
.stepper { display: flex; align-items: center; border: 1rpx solid var(--ys-border); border-radius: 12rpx; overflow: hidden; }
.stepper-btn { width: 64rpx; height: 60rpx; line-height: 60rpx; text-align: center; background: var(--ys-bg); font-size: 32rpx; }
.stepper-value { width: 72rpx; height: 60rpx; line-height: 60rpx; text-align: center; font-weight: 600; }
.total-row {
  margin-top: 18rpx; padding-top: 18rpx; border-top: 1rpx dashed var(--ys-border);
  display: flex; align-items: baseline; justify-content: space-between; font-size: 27rpx;
}
.total-price { color: var(--ys-primary-dark); font-size: 40rpx; font-weight: 800; }
.sheet-mask { position: fixed; inset: 0; background: rgba(0, 0, 0, 0.45); z-index: 300; display: flex; align-items: flex-end; }
.sheet {
  width: 100%; padding: 32rpx 28rpx calc(24rpx + env(safe-area-inset-bottom));
  background: #fff; border-radius: 28rpx 28rpx 0 0;
}
.sheet-title { text-align: center; font-size: 32rpx; font-weight: 700; margin-bottom: 24rpx; }
.sheet-empty { padding: 40rpx 0; text-align: center; color: var(--ys-text-muted); font-size: 25rpx; }
.sheet-item { display: flex; align-items: center; padding: 18rpx; border-radius: 16rpx; margin-bottom: 12rpx; background: var(--ys-bg); }
.sheet-item.active { background: rgba(22, 134, 90, 0.1); }
.sheet-avatar {
  width: 68rpx; height: 68rpx; border-radius: 50%;
  background: linear-gradient(145deg, #76c79d, #16865a); color: #fff;
  display: flex; align-items: center; justify-content: center; font-weight: 700;
}
.sheet-copy { flex: 1; margin-left: 16rpx; }
.sheet-name { font-size: 28rpx; font-weight: 600; }
.sheet-sub { margin-top: 4rpx; color: var(--ys-text-muted); font-size: 22rpx; }
.sheet-check { color: var(--ys-primary); font-size: 30rpx; font-weight: 700; }
.sheet-cancel { margin-top: 16rpx; height: 82rpx; line-height: 82rpx; text-align: center; border-radius: 14rpx; background: var(--ys-bg); color: var(--ys-text-secondary); font-size: 27rpx; }
.picker-row { display: flex; align-items: center; justify-content: space-between; min-height: 94rpx; border-bottom: 1rpx solid var(--ys-border); }
.picker-value { color: var(--ys-primary-dark); font-weight: 600; font-size: 28rpx; }
.sheet-confirm { margin-top: 24rpx; height: 88rpx; line-height: 88rpx; text-align: center; border-radius: 16rpx; background: var(--ys-primary); color: #fff; font-weight: 700; }
</style>
