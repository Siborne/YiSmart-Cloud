<template>
  <view class="ys-page">
    <nav-bar title="订单支付" :is-show-back="true" />
    <view class="pay-card">
      <view class="pay-label">待支付金额</view>
      <view class="pay-amount">¥{{ money(amount) }}</view>
      <view class="pay-order">订单号 {{ orderId || '--' }}</view>
    </view>
    <view class="ys-section">
      <view class="ys-row"><text class="ys-row__label">支付方式</text><text class="ys-row__value">微信支付</text></view>
      <view class="ys-row"><text class="ys-row__label">支付说明</text><text class="ys-row__value">支付结果以服务端订单状态为准</text></view>
    </view>
    <view class="ys-section tip">
      当前小程序端不直接发起微信预支付，请前往账单或订单详情完成支付并刷新状态。
    </view>
    <view class="ys-bottom-bar">
      <button class="ys-btn-outline" @tap="toOrder">返回订单</button>
      <button class="ys-btn-primary" @tap="toBill">去账单支付</button>
    </view>
  </view>
</template>

<script setup>
import { ref } from 'vue'
import { onLoad } from '@dcloudio/uni-app'
import { money } from '@/utils/format'

const orderId = ref('')
const amount = ref(0)

onLoad((options) => {
  orderId.value = options?.orderId || ''
  amount.value = options?.amount || 0
})

function toOrder() {
  uni.reLaunch({ url: '/pages/subPages/order/index' })
}

function toBill() {
  uni.reLaunch({ url: '/pages/subPages/bill/index' })
}
</script>

<style scoped>
.pay-card {
  margin: 24rpx; padding: 48rpx 28rpx; border-radius: 24rpx;
  background: linear-gradient(145deg, #1b9a67, #0f6b47); color: #fff; text-align: center;
}
.pay-label { color: rgba(255, 255, 255, 0.8); font-size: 24rpx; }
.pay-amount { margin-top: 14rpx; font-size: 72rpx; font-weight: 800; line-height: 1.1; }
.pay-order { margin-top: 16rpx; color: rgba(255, 255, 255, 0.8); font-size: 22rpx; }
.tip { color: var(--ys-text-muted); font-size: 24rpx; line-height: 1.7; }
</style>
