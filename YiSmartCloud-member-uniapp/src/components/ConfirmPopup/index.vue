<template>
  <view v-if="visible" class="mask" @tap="close">
    <view class="panel" @tap.stop>
      <view class="title">{{ title }}</view>
      <view class="content">{{ content }}</view>
      <view class="actions">
        <view class="action cancel" @tap="close">取消</view>
        <view class="action confirm" @tap="confirm">确定</view>
      </view>
    </view>
  </view>
</template>

<script setup>
import { ref } from 'vue'

const visible = ref(false)
const title = ref('提示')
const content = ref('')
const emit = defineEmits(['confirm'])

function open(options = {}) {
  title.value = options.title || '提示'
  content.value = options.content || ''
  visible.value = true
}

function close() {
  visible.value = false
}

function confirm() {
  visible.value = false
  emit('confirm')
}

defineExpose({ open, close })
</script>

<style scoped>
.mask {
  position: fixed;
  inset: 0;
  background: rgba(0, 0, 0, 0.45);
  z-index: 200;
  display: flex;
  align-items: center;
  justify-content: center;
}
.panel {
  width: 600rpx;
  background: #fff;
  border-radius: 24rpx;
  padding: 40rpx 32rpx 0;
}
.title {
  text-align: center;
  font-size: 34rpx;
  font-weight: 700;
}
.content {
  margin-top: 24rpx;
  color: var(--ys-text-secondary);
  font-size: 28rpx;
  line-height: 1.6;
  text-align: center;
}
.actions {
  display: flex;
  margin: 40rpx -32rpx 0;
  border-top: 1rpx solid var(--ys-border);
}
.action {
  flex: 1;
  height: 96rpx;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 30rpx;
}
.cancel { color: var(--ys-text-muted); border-right: 1rpx solid var(--ys-border); }
.confirm { color: var(--ys-primary); font-weight: 700; }
</style>
