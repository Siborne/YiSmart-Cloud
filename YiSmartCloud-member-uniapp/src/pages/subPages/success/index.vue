<template>
  <view class="ys-page success-page">
    <nav-bar :title="title" :is-show-back="true" />
    <view class="success-card">
      <view class="success-icon">✓</view>
      <view class="success-title">{{ title }}</view>
      <view class="success-desc">{{ description }}</view>
      <view v-if="orderId" class="order-no">订单号 {{ orderId }}</view>
      <view class="success-actions">
        <button class="ys-btn-primary" @tap="toOrder">查看订单</button>
        <button class="ys-btn-outline" @tap="toHome">返回首页</button>
      </view>
    </view>
  </view>
</template>

<script setup>
import { computed, ref } from 'vue'
import { onLoad } from '@dcloudio/uni-app'

const from = ref('service')
const orderId = ref('')

const title = computed(() => {
  return { service: '订单提交成功', bill: '账单支付成功', pay: '支付成功' }[from.value] || '操作成功'
})

const description = computed(() => {
  return {
    service: '服务订单已创建，请等待工作人员联系确认。',
    bill: '账单已完成支付，感谢您的信任。',
    pay: '支付流程已完成，可在订单中查看最新状态。'
  }[from.value] || '操作已完成。'
})

onLoad((options) => {
  from.value = options?.from || 'service'
  orderId.value = options?.orderId || ''
})

function toOrder() {
  uni.reLaunch({ url: '/pages/subPages/order/index' })
}

function toHome() {
  uni.reLaunch({ url: '/pages/index/index' })
}
</script>

<style scoped>
.success-page { background: linear-gradient(180deg, #f2fbf7 0%, #f3f3f5 38%); }
.success-card {
  margin: 80rpx 40rpx 0; padding: 48rpx 32rpx;
  background: #fff; border-radius: 24rpx; box-shadow: var(--ys-shadow);
  text-align: center;
}
.success-icon {
  width: 116rpx; height: 116rpx; margin: 0 auto; border-radius: 50%;
  background: linear-gradient(145deg, #51d59b, #20a97d); color: #fff;
  font-size: 58rpx; font-weight: 800; line-height: 116rpx;
}
.success-title { margin-top: 26rpx; font-size: 38rpx; font-weight: 800; }
.success-desc { margin-top: 12rpx; color: var(--ys-text-muted); font-size: 24rpx; line-height: 1.6; }
.order-no { margin-top: 18rpx; color: var(--ys-text-secondary); font-size: 23rpx; }
.success-actions { margin-top: 36rpx; display: flex; flex-direction: column; gap: 16rpx; }
</style>
