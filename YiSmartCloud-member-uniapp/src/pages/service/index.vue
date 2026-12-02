<template>
  <view class="ys-page service-page">
    <nav-bar title="服务项目" :is-show-back="false" :is-show-search="true" :params="{ name: keyword }" />
    <view class="service-hero">
      <view class="service-hero-title">专业照护，随时可约</view>
      <view class="service-hero-sub">选择服务项目，为家人预约上门照护</view>
      <view class="search-box">
        <text class="search-icon">⌕</text>
        <input
          v-model="keyword"
          class="search-input"
          maxlength="20"
          confirm-type="search"
          placeholder="搜索护理、康复、陪伴等服务"
          @confirm="handleSearch"
        />
        <view v-if="keyword" class="clear" @tap="clearSearch">×</view>
      </view>
    </view>

    <view class="filter-row">
      <view
        v-for="item in categories"
        :key="item.value"
        class="filter-item"
        :class="{ active: category === item.value }"
        @tap="changeCategory(item.value)"
      >{{ item.label }}</view>
    </view>

    <view v-if="loading" class="ys-section state">
      <view class="loading-dot" />
      <text class="ys-muted">正在加载服务项目</text>
    </view>
    <empty-page
      v-else-if="!list.length"
      text="暂无服务项目"
      hint="换个关键词试试，或稍后刷新"
      action-text="清空搜索"
      @action="clearSearch"
    />
    <view v-else class="service-grid">
      <view v-for="item in list" :key="item.id" class="service-card" @tap="toDetail(item)">
        <view class="cover">
          <image :src="item.image || '/static/banner.png'" mode="aspectFill" />
          <view class="cover-tag">{{ item.unit || '次' }}</view>
        </view>
        <view class="card-body">
          <view class="card-name">{{ item.name || '服务项目' }}</view>
          <view class="card-desc">{{ item.nursingRequirement || '专业护理服务' }}</view>
          <view class="card-foot">
            <view class="price"><text class="price-symbol">¥</text>{{ money(item.price) }}</view>
            <view class="book-btn">预约</view>
          </view>
        </view>
      </view>
    </view>

    <uni-footer page-path="/pages/service/index" />
  </view>
</template>

<script setup>
import { ref } from 'vue'
import { onLoad, onPullDownRefresh, onShow } from '@dcloudio/uni-app'
import { getServiceList } from '@/api/service'
import { money } from '@/utils/format'

const list = ref([])
const keyword = ref('')
const loading = ref(true)
const category = ref('all')
const categories = [
  { label: '全部', value: 'all' },
  { label: '生活照护', value: 'life' },
  { label: '医疗护理', value: 'medical' },
  { label: '康复训练', value: 'rehab' }
]

onLoad((options) => {
  keyword.value = options?.name || ''
})

onShow(fetchList)

onPullDownRefresh(async () => {
  await fetchList()
  uni.stopPullDownRefresh()
})

async function fetchList() {
  loading.value = true
  try {
    const params = { pageNum: 1, pageSize: 100, status: 1 }
    if (keyword.value.trim()) params.name = keyword.value.trim()
    if (category.value !== 'all') params.category = category.value
    const res = await getServiceList(params)
    list.value = Array.isArray(res.rows) ? res.rows : []
  } catch (e) {
    list.value = []
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  fetchList()
}

function clearSearch() {
  keyword.value = ''
  fetchList()
}

function changeCategory(value) {
  category.value = value
  fetchList()
}

function toDetail(item) {
  uni.navigateTo({ url: `/pages/service/details?id=${item.id}` })
}
</script>

<style scoped>
.service-page { padding-bottom: calc(140rpx + env(safe-area-inset-bottom)); }
.service-hero {
  padding: 28rpx 24rpx 34rpx;
  background: linear-gradient(135deg, #eaf6f0 0%, #f7fcf9 100%);
}
.service-hero-title { font-size: 36rpx; font-weight: 800; color: #1c4a38; }
.service-hero-sub { margin-top: 8rpx; color: #6d8b7d; font-size: 23rpx; }
.search-box {
  margin-top: 22rpx; height: 78rpx; padding: 0 22rpx;
  border-radius: 39rpx; background: #fff;
  display: flex; align-items: center; gap: 10rpx;
  box-shadow: 0 8rpx 20rpx rgba(22, 84, 60, 0.08);
}
.search-icon { color: var(--ys-text-muted); font-size: 32rpx; }
.search-input { flex: 1; height: 78rpx; font-size: 25rpx; }
.clear {
  width: 36rpx; height: 36rpx; line-height: 34rpx; text-align: center;
  border-radius: 50%; background: #ececec; color: #999; font-size: 26rpx;
}
.filter-row { padding: 18rpx 24rpx 4rpx; display: flex; gap: 14rpx; }
.filter-item {
  height: 56rpx; line-height: 56rpx; padding: 0 22rpx;
  border-radius: 28rpx; background: #fff; color: var(--ys-text-secondary); font-size: 23rpx;
}
.filter-item.active { color: #fff; background: var(--ys-primary); font-weight: 600; }
.state { display: flex; align-items: center; gap: 16rpx; }
.loading-dot { width: 16rpx; height: 16rpx; border-radius: 50%; background: var(--ys-primary); }
.service-grid { padding: 16rpx 24rpx; display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 18rpx; }
.service-card { overflow: hidden; border-radius: 20rpx; background: #fff; box-shadow: var(--ys-shadow); }
.cover { position: relative; height: 210rpx; }
.cover image { width: 100%; height: 100%; }
.cover-tag {
  position: absolute; right: 12rpx; top: 12rpx;
  padding: 4rpx 12rpx; border-radius: 999rpx;
  color: #fff; background: rgba(0, 0, 0, 0.38); font-size: 20rpx;
}
.card-body { padding: 16rpx; }
.card-name { font-size: 28rpx; font-weight: 700; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.card-desc {
  margin-top: 6rpx; color: var(--ys-text-muted); font-size: 22rpx;
  overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
}
.card-foot { margin-top: 14rpx; display: flex; align-items: center; justify-content: space-between; }
.price { color: var(--ys-primary-dark); font-size: 34rpx; font-weight: 800; }
.price-symbol { font-size: 22rpx; margin-right: 2rpx; }
.book-btn {
  height: 48rpx; line-height: 48rpx; padding: 0 18rpx;
  border-radius: 24rpx; background: var(--ys-primary); color: #fff; font-size: 21rpx;
}
</style>
