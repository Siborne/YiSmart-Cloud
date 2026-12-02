<template>
  <view class="nav-wrap" :style="{ paddingTop: `${statusBarHeight}px` }">
    <view class="nav-inner" :style="{ height: `${navHeight}px` }">
      <view v-if="isShowBack" class="left" @tap="handleTo">
        <image class="back-icon" :src="src || '/static/arrows.png'" mode="aspectFit" />
      </view>
      <view class="title" :class="{ 'title--left': isShowBack }">{{ title }}</view>
      <view v-if="isShowSearch" class="search" @tap="handleSearch">
        <view class="search-pill">
          <text class="search-icon">⌕</text>
          <text>搜索</text>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup>
import { ref, onMounted } from 'vue'

const props = defineProps({
  title: { type: String, default: '' },
  handleToLink: { type: Function, default: null },
  src: { type: String, default: '/static/arrows.png' },
  isShowBack: { type: Boolean, default: false },
  isShowSearch: { type: Boolean, default: false },
  params: { type: Object, default: () => ({}) }
})

const statusBarHeight = ref(20)
const navHeight = ref(44)

onMounted(() => {
  try {
    const info = uni.getSystemInfoSync()
    statusBarHeight.value = info.statusBarHeight || 20
    const rect = uni.getMenuButtonBoundingClientRect()
    navHeight.value = rect.height || 44
  } catch (e) {
    statusBarHeight.value = 20
    navHeight.value = 44
  }
})

const handleTo = () => {
  if (props.handleToLink) {
    props.handleToLink()
    return
  }
  uni.navigateBack({
    fail: () => {
      uni.reLaunch({ url: '/pages/index/index' })
    }
  })
}

const handleSearch = () => {
  const params = props.params || {}
  const name = params.name || ''
  uni.navigateTo({ url: `/pages/subPages/search/index?name=${name}` })
}
</script>

<style scoped>
.nav-wrap { background: #fff; position: sticky; top: 0; z-index: 20; }
.nav-inner {
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 0 24rpx;
  position: relative;
}
.left {
  position: absolute;
  left: 24rpx;
  top: 50%;
  transform: translateY(-50%);
  width: 60rpx;
  height: 60rpx;
  display: flex;
  align-items: center;
}
.back-icon { width: 36rpx; height: 36rpx; transform: rotate(180deg); }
.title { font-size: 34rpx; font-weight: 700; color: var(--ys-text); }
.title--left { margin-right: 80rpx; }
.search { position: absolute; right: 24rpx; }
.search-pill {
  height: 56rpx;
  padding: 0 22rpx;
  border-radius: 28rpx;
  background: var(--ys-bg);
  color: var(--ys-text-muted);
  font-size: 24rpx;
  display: flex;
  align-items: center;
  gap: 8rpx;
}
.search-icon { font-size: 30rpx; line-height: 1; }
</style>
