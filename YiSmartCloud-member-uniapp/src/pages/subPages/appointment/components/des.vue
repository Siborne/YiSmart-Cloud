<template>
  <view class="ys-page">
    <nav-bar title="预约说明" :is-show-back="true" />
    <view class="ys-section">
      <view class="ys-section-title">到访须知</view>
      <view v-for="(item, index) in rules" :key="index" class="rule">
        <view class="rule-index">{{ index + 1 }}</view>
        <view class="rule-text">{{ item }}</view>
      </view>
    </view>
  </view>
</template>

<script setup>
const rules = [
  '请至少提前一天提交预约，并选择合适的到访时段。',
  '探访预约需填写在院家人姓名，到院后请出示预约记录。',
  '参观预约请填写同行人数，机构会安排顾问接待。',
  '如需取消预约，请在「我的预约」中操作。',
  '如遇特殊情况，请致电机构客服 400-800-8888。'
]
</script>

<style scoped>
.rule { display: flex; gap: 16rpx; padding: 18rpx 0; border-bottom: 1rpx solid var(--ys-border); }
.rule:last-child { border-bottom: 0; }
.rule-index {
  width: 40rpx; height: 40rpx; border-radius: 50%; flex-shrink: 0;
background: rgba(22, 134, 90, 0.1); color: var(--ys-primary-dark);
  font-size: 21rpx; font-weight: 700; text-align: center; line-height: 40rpx;
}
.rule-text { flex: 1; color: var(--ys-text-secondary); font-size: 25rpx; line-height: 1.65; }
</style>
