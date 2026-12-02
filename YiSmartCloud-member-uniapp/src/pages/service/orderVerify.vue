<template>
  <view class="ys-page ys-page--form">
    <nav-bar title="确认订单" :is-show-back="true" />
    <view v-if="!form.projectId" class="ys-section">
      <empty-page text="订单信息已失效" hint="请返回服务详情重新选择" action-text="返回服务" @action="backToService" />
    </view>
    <template v-else>
      <view class="ys-section project-card">
        <image class="project-img" :src="form.projectImage || '/static/banner.png'" mode="aspectFill" />
        <view class="project-copy">
          <view class="project-name">{{ form.projectName }}</view>
          <view class="project-price">¥{{ money(form.price) }}<text class="project-unit">/{{ form.unit || '次' }}</text></view>
        </view>
      </view>

      <view class="ys-section">
        <view class="ys-section-title">服务信息</view>
        <view class="ys-row">
          <text class="ys-row__label">服务家人</text>
          <text class="ys-row__value">{{ form.elderName }}</text>
        </view>
        <view class="ys-row">
          <text class="ys-row__label">期望服务时间</text>
          <text class="ys-row__value">{{ formatDateTime(form.expectedServiceTime) }}</text>
        </view>
        <view class="ys-row">
          <text class="ys-row__label">服务数量</text>
          <text class="ys-row__value">{{ form.count }} {{ form.unit || '次' }}</text>
        </view>
        <view class="ys-row">
          <text class="ys-row__label">小计</text>
          <text class="ys-row__value total">¥{{ money(form.total) }}</text>
        </view>
      </view>

      <view class="ys-section">
        <view class="ys-section-title">备注</view>
        <textarea v-model="remark" class="ys-field-area" maxlength="50" placeholder="可填写服务偏好或注意事项（选填）" />
        <view class="count-tip">{{ remark.length }}/50</view>
      </view>

      <view class="ys-bottom-bar">
        <button class="ys-btn-primary" :loading="submitting" @tap="submit">提交订单</button>
      </view>
    </template>
  </view>
</template>

<script setup>
import { reactive, ref } from 'vue'
import { onLoad } from '@dcloudio/uni-app'
import { createServiceOrder } from '@/api/service'
import { formatDateTime, money } from '@/utils/format'

const form = reactive({})
const remark = ref('')
const submitting = ref(false)

onLoad((options) => {
  if (options?.data) {
    try {
      Object.assign(form, JSON.parse(decodeURIComponent(options.data)))
    } catch (e) {
      // invalid payload, keep empty state
    }
  }
})

async function submit() {
  if (!form.projectId) return
  submitting.value = true
  try {
    const res = await createServiceOrder({
      projectId: Number(form.projectId),
      elderId: Number(form.elderId),
      familyMemberId: Number(form.familyMemberId),
      count: Number(form.count || 1),
      expectedServiceTime: form.expectedServiceTime,
      remark: remark.value.trim()
    })
    const orderId = res.data?.orderId || res.data?.orderNo || res.data?.id || ''
    uni.redirectTo({
      url: `/pages/subPages/success/index?from=service&orderId=${orderId}`
    })
  } catch (e) {
    // request 层已提示
  } finally {
    submitting.value = false
  }
}

function backToService() {
  uni.reLaunch({ url: '/pages/service/index' })
}
</script>

<style scoped>
.project-card { display: flex; gap: 20rpx; }
.project-img { width: 150rpx; height: 150rpx; border-radius: 16rpx; flex-shrink: 0; }
.project-copy { flex: 1; min-width: 0; display: flex; flex-direction: column; justify-content: center; }
.project-name { font-size: 32rpx; font-weight: 700; }
.project-price { margin-top: 12rpx; color: var(--ys-primary-dark); font-size: 38rpx; font-weight: 800; }
.project-unit { margin-left: 4rpx; color: var(--ys-text-muted); font-size: 22rpx; font-weight: 400; }
.total { color: var(--ys-primary-dark); font-size: 34rpx; font-weight: 800; }
.count-tip { margin-top: 8rpx; text-align: right; color: var(--ys-text-muted); font-size: 21rpx; }
</style>
