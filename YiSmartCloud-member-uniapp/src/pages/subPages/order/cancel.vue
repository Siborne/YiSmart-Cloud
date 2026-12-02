<template>
  <view class="ys-page ys-page--form">
    <nav-bar title="取消订单" :is-show-back="true" />
    <view class="ys-section">
      <view class="ys-section-title">订单编号</view>
      <view class="order-id">{{ orderId || '--' }}</view>
      <view class="ys-section-title reason-title">取消原因</view>
      <view class="reason-list">
        <view
          v-for="item in reasons"
          :key="item"
          class="reason-item"
          :class="{ active: reason === item }"
          @tap="reason = item"
        >{{ item }}</view>
      </view>
      <textarea v-model="remark" class="ys-field-area remark-input" maxlength="100" placeholder="补充说明（选填）" />
    </view>
    <view class="ys-bottom-bar">
      <button class="ys-btn-primary" :loading="submitting" @tap="submit">确认取消</button>
    </view>
  </view>
</template>

<script setup>
import { ref } from 'vue'
import { onLoad } from '@dcloudio/uni-app'
import { cancelOrder } from '@/api/order'

const reasons = ['时间冲突', '服务内容变更', '误下单', '其他原因']
const orderId = ref('')
const reason = ref('时间冲突')
const remark = ref('')
const submitting = ref(false)

onLoad((options) => {
  orderId.value = options?.id || ''
})

async function submit() {
  if (!orderId.value) {
    uni.showToast({ title: '缺少订单编号', icon: 'none' })
    return
  }
  submitting.value = true
  try {
    const fullReason = remark.value.trim() ? `${reason.value}：${remark.value.trim()}` : reason.value
    await cancelOrder({ orderId: orderId.value, reason: fullReason })
    uni.showToast({ title: '订单已取消', icon: 'none' })
    setTimeout(() => uni.redirectTo({ url: '/pages/subPages/order/index' }), 400)
  } catch (e) {
    // request 层已提示
  } finally {
    submitting.value = false
  }
}
</script>

<style scoped>
.order-id { padding: 20rpx; border-radius: 14rpx; background: var(--ys-bg); color: var(--ys-text); font-size: 27rpx; word-break: break-all; }
.reason-title { margin-top: 30rpx; }
.reason-list { display: grid; grid-template-columns: 1fr 1fr; gap: 14rpx; }
.reason-item {
  height: 76rpx; line-height: 76rpx; text-align: center; border-radius: 14rpx;
  background: var(--ys-bg); color: var(--ys-text-secondary); font-size: 25rpx;
  border: 2rpx solid transparent;
}
.reason-item.active { color: var(--ys-primary-dark); background: rgba(22, 134, 90, 0.08); border-color: rgba(22, 134, 90, 0.4); font-weight: 600; }
.remark-input { margin-top: 18rpx; }
</style>
