<template>
  <view class="ys-page ys-page--form">
    <nav-bar title="订单详情" :is-show-back="true" />
    <view v-if="loading" class="ys-section state">
      <view class="loading-dot" />
      <text class="ys-muted">正在加载订单详情</text>
    </view>
    <empty-page v-else-if="!detail.id" text="订单不存在" hint="请返回订单列表重新进入" />
    <template v-else>
      <view class="status-banner" :class="`status-banner--${statusTone(detail.status)}`">
        <view class="status-title">{{ orderStatusText(detail.status) }}</view>
        <view class="status-desc">{{ statusDesc }}</view>
      </view>

      <view class="ys-section">
        <view class="ys-section-title">订单信息</view>
        <view class="ys-row"><text class="ys-row__label">订单号</text><text class="ys-row__value">{{ detail.orderNo || detail.id }}</text></view>
        <view class="ys-row"><text class="ys-row__label">服务项目ID</text><text class="ys-row__value">{{ detail.projectId || '--' }}</text></view>
        <view class="ys-row"><text class="ys-row__label">服务数量</text><text class="ys-row__value">{{ detail.count || 1 }}</text></view>
        <view class="ys-row"><text class="ys-row__label">期望服务时间</text><text class="ys-row__value">{{ formatDateTime(detail.expectedServiceTime) }}</text></view>
        <view class="ys-row"><text class="ys-row__label">下单时间</text><text class="ys-row__value">{{ formatDateTime(detail.createTime) }}</text></view>
        <view v-if="detail.remark" class="ys-row"><text class="ys-row__label">备注</text><text class="ys-row__value">{{ detail.remark }}</text></view>
      </view>

      <view class="ys-section">
        <view class="ys-section-title">费用信息</view>
        <view class="ys-row"><text class="ys-row__label">服务单价</text><text class="ys-row__value">¥{{ money(detail.unitPrice) }}</text></view>
        <view class="ys-row"><text class="ys-row__label">订单金额</text><text class="ys-row__value amount">¥{{ money(detail.totalAmount) }}</text></view>
        <view class="ys-row"><text class="ys-row__label">支付状态</text><text class="ys-row__value">{{ Number(detail.payStatus) === 1 ? '已支付' : '未支付' }}</text></view>
        <view v-if="detail.billId" class="ys-row"><text class="ys-row__label">关联账单</text><text class="ys-row__value">{{ detail.billId }}</text></view>
      </view>

      <view v-if="detail.cancelReason || detail.refundReason" class="ys-section">
        <view class="ys-section-title">原因记录</view>
        <view v-if="detail.cancelReason" class="reason"><text class="reason-label">取消原因</text><text>{{ detail.cancelReason }}</text></view>
        <view v-if="detail.refundReason" class="reason"><text class="reason-label">退款原因</text><text>{{ detail.refundReason }}</text></view>
      </view>

      <view class="ys-section">
        <view class="ys-section-title">相关操作</view>
        <view class="op-list">
          <view class="op-item" @tap="toBill">查看账单</view>
          <view class="op-item" @tap="contact">联系客服</view>
          <view v-if="Number(detail.status) === 0" class="op-item danger" @tap="toCancel">取消订单</view>
          <view v-if="Number(detail.payStatus) === 1 && Number(detail.status) === 1" class="op-item danger" @tap="refund">申请退款</view>
          <view v-if="Number(detail.status) !== 0" class="op-item danger" @tap="remove">删除订单</view>
        </view>
      </view>
    </template>
  </view>
</template>

<script setup>
import { computed, reactive, ref } from 'vue'
import { onLoad } from '@dcloudio/uni-app'
import { getOrderDetail, orderDelete, orderRefund } from '@/api/order'
import { formatDateTime, money, orderStatusText } from '@/utils/format'

const loading = ref(true)
const detail = reactive({})
const id = ref('')

const statusDesc = computed(() => {
  return {
    0: '请尽快完成支付，超时订单可能自动关闭',
    1: '服务已预约，请等待工作人员履约',
    2: '订单已取消',
    3: '退款已处理，请留意到账信息',
    4: '服务已完成，感谢您的信任'
  }[Number(detail.status)] || '订单状态更新中'
})

onLoad(async (options) => {
  id.value = options?.id || ''
  if (!id.value) {
    loading.value = false
    return
  }
  try {
    const res = await getOrderDetail(id.value)
    Object.assign(detail, res.data || {})
  } catch (e) {
    // request 层已提示
  } finally {
    loading.value = false
  }
})

function statusTone(status) {
  return { 0: 'pending', 1: 'active', 2: 'muted', 3: 'muted', 4: 'success' }[Number(status)] || 'default'
}

function toCancel() {
  uni.navigateTo({ url: `/pages/subPages/order/cancel?id=${id.value}` })
}

function toBill() {
  if (!detail.billId) {
    uni.showToast({ title: '该订单暂无关联账单', icon: 'none' })
    return
  }
  uni.navigateTo({ url: `/pages/subPages/bill/index?billId=${detail.billId}` })
}

function contact() {
  uni.makePhoneCall({ phoneNumber: '4008008888' })
}

async function refund() {
  uni.showModal({
    title: '申请退款',
    editable: true,
    placeholderText: '请输入退款原因',
    success: async (res) => {
      if (!res.confirm) return
      try {
        await orderRefund({ orderId: Number(id.value), reason: res.content || '用户申请退款' })
        uni.showToast({ title: '退款申请已提交', icon: 'none' })
        setTimeout(() => uni.navigateBack({ delta: 1 }), 400)
      } catch (e) {
        // request 层已提示
      }
    }
  })
}

async function remove() {
  uni.showModal({
    title: '删除订单',
    content: '确定删除该订单吗？删除后不可恢复。',
    success: async (res) => {
      if (!res.confirm) return
      try {
        await orderDelete(id.value)
        uni.showToast({ title: '已删除', icon: 'none' })
        setTimeout(() => uni.redirectTo({ url: '/pages/subPages/order/index' }), 400)
      } catch (e) {
        // request 层已提示
      }
    }
  })
}
</script>

<style scoped>
.state { display: flex; align-items: center; gap: 16rpx; }
.loading-dot { width: 16rpx; height: 16rpx; border-radius: 50%; background: var(--ys-primary); }
.status-banner { margin: 20rpx 24rpx 0; padding: 30rpx; border-radius: 22rpx; }
.status-banner--pending { background: linear-gradient(135deg, #fff4e5, #fffaf2); }
.status-banner--active { background: linear-gradient(135deg, #eaf0ff, #f7f9ff); }
.status-banner--success { background: linear-gradient(135deg, #e7f8f1, #f5fdf9); }
.status-banner--muted { background: #f1f1f1; }
.status-title { font-size: 36rpx; font-weight: 800; }
.status-desc { margin-top: 10rpx; color: var(--ys-text-secondary); font-size: 24rpx; line-height: 1.5; }
.amount { color: var(--ys-primary-dark); font-size: 34rpx; font-weight: 800; }
.reason { padding: 16rpx 0; color: var(--ys-text-secondary); font-size: 25rpx; line-height: 1.6; }
.reason-label { display: block; margin-bottom: 6rpx; color: var(--ys-text-muted); font-size: 22rpx; }
.op-list { display: flex; flex-wrap: wrap; gap: 14rpx; }
.op-item {
  min-width: 180rpx; height: 64rpx; line-height: 64rpx; padding: 0 24rpx;
  border-radius: 32rpx; text-align: center; background: var(--ys-bg);
  color: var(--ys-text-secondary); font-size: 24rpx;
}
.op-item.danger { color: var(--ys-danger); background: var(--ys-danger-soft); }
</style>
