<template>
  <view class="foot-wrap">
    <view
      v-for="(item, index) in tabbar"
      :key="item.pagePath"
      class="tab"
      :class="{ active: activeIndex === index }"
      @tap="changeTab(item, index)"
    >
      <image :src="currentPage === index ? item.selectedIconPath : item.iconPath" class="icon" />
      <text class="label">{{ item.text }}</text>
    </view>
  </view>
</template>

<script setup>
import { computed, ref } from 'vue'
import { getFootStatus, setFootStatus } from '@/utils/state'
import { requireLogin } from '@/utils/auth'

const props = defineProps({ pagePath: { type: String, required: true } })
const tabbar = [
  { pagePath: '/pages/index/index', text: '首页', iconPath: '/static/home.png', selectedIconPath: '/static/homeHover.png' },
  { pagePath: '/pages/family/index', text: '家人', iconPath: '/static/family.png', selectedIconPath: '/static/familyHover.png' },
  { pagePath: '/pages/service/index', text: '服务', iconPath: '/static/serve.png', selectedIconPath: '/static/serveHover.png' },
  { pagePath: '/pages/my/index', text: '我的', iconPath: '/static/my.png', selectedIconPath: '/static/myHover.png' }
]
const activeIndex = computed(() => {
  const matched = tabbar.findIndex((item) => item.pagePath === props.pagePath)
  return matched >= 0 ? matched : getFootStatus()
})
const currentPage = computed(() => activeIndex.value)

function changeTab(item, index) {
  if (item.pagePath === props.pagePath) return
  if (index !== 0 && index !== 2) {
    if (!requireLogin(item.pagePath.replace(/^\//, ''))) return
  }
  setFootStatus(index)
  uni.reLaunch({ url: item.pagePath })
}
</script>

<style scoped>
.foot-wrap {
  position: fixed;
  left: 0;
  right: 0;
  bottom: 0;
  height: calc(104rpx + env(safe-area-inset-bottom));
  padding-bottom: env(safe-area-inset-bottom);
  display: flex;
  background: rgba(255, 255, 255, 0.96);
  backdrop-filter: blur(12px);
  border-top: 1rpx solid var(--ys-border);
  z-index: 100;
}
.tab { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; color: #8b8b8b; }
.tab.active { color: var(--ys-primary); font-weight: 700; }
.icon { width: 44rpx; height: 44rpx; margin-bottom: 4rpx; }
.label { font-size: 22rpx; line-height: 1.2; }
</style>
