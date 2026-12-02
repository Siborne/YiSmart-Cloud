<template>
  <view class="ys-page search-page">
    <nav-bar title="搜索服务" :is-show-back="true" />
    <view class="search-wrap">
      <view class="search-box">
        <text class="search-icon">⌕</text>
        <input
          v-model="keyword"
          class="search-input"
          focus
          maxlength="30"
          confirm-type="search"
          placeholder="搜索护理、康复、陪伴等服务"
          @confirm="search"
        />
        <view v-if="keyword" class="clear" @tap="keyword = ''">×</view>
      </view>
      <view class="search-btn" @tap="search">搜索</view>
    </view>

    <view v-if="!keyword && history.length" class="ys-section">
      <view class="ys-section-title">
        <text>历史搜索</text>
        <text class="clear-history" @tap="clearHistory">清空</text>
      </view>
      <view class="history-list">
        <view v-for="item in history" :key="item" class="history-item" @tap="useHistory(item)">{{ item }}</view>
      </view>
    </view>

    <view v-if="loading" class="ys-section state">
      <view class="loading-dot" />
      <text class="ys-muted">正在搜索</text>
    </view>
    <empty-page v-else-if="searched && !list.length" text="没有找到相关服务" hint="换个关键词试试" />
    <view v-else-if="list.length" class="result-list">
      <view v-for="item in list" :key="item.id" class="result-card" @tap="toDetail(item)">
        <image class="result-img" :src="item.image || '/static/banner.png'" mode="aspectFill" />
        <view class="result-copy">
          <view class="result-name">{{ item.name }}</view>
          <view class="result-desc">{{ item.nursingRequirement || '专业护理服务' }}</view>
          <view class="result-foot">
            <text class="result-price">¥{{ money(item.price) }}</text>
            <text class="result-unit">/{{ item.unit || '次' }}</text>
          </view>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup>
import { ref } from 'vue'
import { onLoad } from '@dcloudio/uni-app'
import { getServiceList } from '@/api/service'
import { money } from '@/utils/format'

const HISTORY_KEY = 'serviceSearchHistory'
const keyword = ref('')
const list = ref([])
const loading = ref(false)
const searched = ref(false)
const history = ref(uni.getStorageSync(HISTORY_KEY) || [])

onLoad((options) => {
  keyword.value = options?.name ? decodeURIComponent(options.name) : ''
  if (keyword.value) search()
})

async function search() {
  const value = keyword.value.trim()
  if (!value) {
    uni.showToast({ title: '请输入搜索关键词', icon: 'none' })
    return
  }
  loading.value = true
  searched.value = true
  saveHistory(value)
  try {
    const res = await getServiceList({ pageNum: 1, pageSize: 100, status: 1, name: value })
    list.value = Array.isArray(res.rows) ? res.rows : []
  } catch (e) {
    list.value = []
  } finally {
    loading.value = false
  }
}

function saveHistory(value) {
  const next = [value, ...history.value.filter((item) => item !== value)].slice(0, 10)
  history.value = next
  uni.setStorageSync(HISTORY_KEY, next)
}

function useHistory(value) {
  keyword.value = value
  search()
}

function clearHistory() {
  history.value = []
  uni.removeStorageSync(HISTORY_KEY)
}

function toDetail(item) {
  uni.navigateTo({ url: `/pages/service/details?id=${item.id}` })
}
</script>

<style scoped>
.search-wrap { padding: 20rpx 24rpx; display: flex; align-items: center; gap: 14rpx; }
.search-box {
  flex: 1; height: 76rpx; padding: 0 20rpx; border-radius: 38rpx;
  background: #fff; display: flex; align-items: center; gap: 10rpx;
}
.search-icon { color: var(--ys-text-muted); font-size: 30rpx; }
.search-input { flex: 1; height: 76rpx; font-size: 25rpx; }
.clear { width: 36rpx; height: 36rpx; line-height: 34rpx; text-align: center; border-radius: 50%; background: #ececec; color: #999; }
.search-btn { color: var(--ys-primary); font-size: 26rpx; font-weight: 600; }
.clear-history { color: var(--ys-text-muted); font-size: 22rpx; font-weight: 400; }
.history-list { display: flex; flex-wrap: wrap; gap: 12rpx; }
.history-item { padding: 12rpx 22rpx; border-radius: 999rpx; background: var(--ys-bg); color: var(--ys-text-secondary); font-size: 23rpx; }
.state { display: flex; align-items: center; gap: 16rpx; }
.loading-dot { width: 16rpx; height: 16rpx; border-radius: 50%; background: var(--ys-primary); }
.result-list { padding: 0 24rpx 32rpx; }
.result-card { display: flex; padding: 18rpx; margin-bottom: 16rpx; background: #fff; border-radius: 20rpx; box-shadow: var(--ys-shadow); }
.result-img { width: 150rpx; height: 150rpx; border-radius: 14rpx; flex-shrink: 0; }
.result-copy { flex: 1; min-width: 0; margin-left: 18rpx; display: flex; flex-direction: column; }
.result-name { font-size: 29rpx; font-weight: 700; }
.result-desc { margin-top: 8rpx; color: var(--ys-text-muted); font-size: 22rpx; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.result-foot { margin-top: auto; display: flex; align-items: baseline; }
.result-price { color: var(--ys-primary-dark); font-size: 32rpx; font-weight: 800; }
.result-unit { margin-left: 4rpx; color: var(--ys-text-muted); font-size: 21rpx; }
</style>
