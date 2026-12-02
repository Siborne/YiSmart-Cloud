<template>
  <view class="ys-page family-page">
    <nav-bar title="我的家人" :is-show-back="false" />
    <view class="family-summary">
      <view>
        <view class="summary-title">已绑定家人</view>
        <view class="summary-sub">绑定后可查看账单、健康数据与服务记录</view>
      </view>
      <view class="summary-count">{{ list.length }}</view>
    </view>

    <view v-if="loading" class="ys-section state">
      <view class="loading-dot" />
      <text class="ys-muted">正在加载家人信息</text>
    </view>
    <empty-page
      v-else-if="!list.length"
      text="还没有绑定家人"
      hint="请准备家人的姓名与档案预留手机号"
      action-text="去绑定"
      @action="toBinding"
    />
    <view v-else class="member-list">
      <view v-for="item in list" :key="item.id" class="member-card">
        <view class="member-main">
          <view class="avatar">{{ nameInitial(item.name) }}</view>
          <view class="member-info">
            <view class="member-name">{{ item.name }}</view>
            <view class="member-meta">
              <text>{{ genderText(item.gender) }}</text>
              <text v-if="item.age">· {{ item.age }}岁</text>
              <text v-if="item.status === 1" class="in-house">在院</text>
            </view>
            <view class="member-health">{{ item.healthStatus || '暂无健康描述' }}</view>
          </view>
        </view>
        <view class="member-actions">
          <view class="member-action" @tap="toBill(item)">账单</view>
          <view class="member-action" @tap="toHealth(item)">健康</view>
          <view class="member-action member-action--danger" @tap="confirmUnbind(item)">解绑</view>
        </view>
      </view>
    </view>

    <view class="bind-fab" @tap="toBinding">+ 绑定家人</view>
    <confirm-popup ref="confirmRef" @confirm="doUnbind" />
    <uni-footer page-path="/pages/family/index" />
  </view>
</template>

<script setup>
import { ref } from 'vue'
import { onShow } from '@dcloudio/uni-app'
import { elderdeleteById, getElderList } from '@/api/family'
import { requireLogin } from '@/utils/auth'
import { nameInitial } from '@/utils/format'

const list = ref([])
const loading = ref(true)
const confirmRef = ref(null)
const pending = ref(null)

onShow(() => {
  if (!requireLogin('pages/family/index')) return
  fetchList()
})

async function fetchList() {
  loading.value = true
  try {
    const res = await getElderList({ pageNum: 1, pageSize: 100 })
    list.value = Array.isArray(res.rows) ? res.rows : []
  } catch (e) {
    list.value = []
  } finally {
    loading.value = false
  }
}

function genderText(gender) {
  return { 1: '男', 2: '女' }[Number(gender)] || '性别未填'
}

function toBinding() {
  if (!requireLogin('pages/family/binding')) return
  uni.navigateTo({ url: '/pages/family/binding' })
}

function toBill(item) {
  uni.navigateTo({ url: `/pages/subPages/bill/index?elderId=${item.id}&name=${encodeURIComponent(item.name || '')}` })
}

function toHealth(item) {
  uni.navigateTo({ url: `/pages/subPages/healthy/index?elderId=${item.id}&name=${encodeURIComponent(item.name || '')}` })
}

function confirmUnbind(item) {
  pending.value = item
  confirmRef.value?.open({
    title: '解绑家人',
    content: `确定解除与「${item.name}」的绑定吗？解除后将无法查看相关数据。`
  })
}

async function doUnbind() {
  if (!pending.value) return
  try {
    await elderdeleteById(pending.value.id)
    uni.showToast({ title: '解绑成功', icon: 'none' })
    pending.value = null
    fetchList()
  } catch (e) {
    // request 层已提示
  }
}
</script>

<style scoped>
.family-page { padding-bottom: calc(150rpx + env(safe-area-inset-bottom)); }
.family-summary {
  margin: 20rpx 24rpx 4rpx;
  padding: 28rpx;
  border-radius: 22rpx;
  background: linear-gradient(135deg, #eef8f2, #f7fcf9);
  border: 1rpx solid #d9ecdf;
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.summary-title { font-size: 32rpx; font-weight: 700; color: #1c4a38; }
.summary-sub { margin-top: 8rpx; color: #6d8b7d; font-size: 22rpx; }
.summary-count { font-size: 56rpx; font-weight: 800; color: var(--ys-primary); line-height: 1; }
.state { display: flex; align-items: center; gap: 16rpx; }
.loading-dot { width: 16rpx; height: 16rpx; border-radius: 50%; background: var(--ys-primary); }
.member-list { padding: 16rpx 24rpx; }
.member-card {
  margin-bottom: 18rpx; padding: 24rpx;
  background: #fff; border-radius: var(--ys-radius-lg); box-shadow: var(--ys-shadow);
  border: 1rpx solid var(--ys-border);
}
.member-main { display: flex; align-items: flex-start; }
.avatar {
  width: 92rpx; height: 92rpx; border-radius: 50%;
  background: linear-gradient(145deg, #76c79d, #16865a);
  color: #fff; font-size: 38rpx; font-weight: 700;
  display: flex; align-items: center; justify-content: center; flex-shrink: 0;
}
.member-info { flex: 1; min-width: 0; margin-left: 20rpx; }
.member-name { font-size: 32rpx; font-weight: 700; }
.member-meta { margin-top: 8rpx; color: var(--ys-text-muted); font-size: 23rpx; display: flex; align-items: center; gap: 8rpx; }
.in-house { color: #1f9d73; background: #e7f8f1; padding: 2rpx 10rpx; border-radius: 999rpx; font-size: 20rpx; }
.member-health {
  margin-top: 10rpx; color: var(--ys-text-secondary); font-size: 23rpx;
  overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
}
.member-actions { margin-top: 20rpx; padding-top: 18rpx; border-top: 1rpx solid var(--ys-border); display: flex; gap: 14rpx; }
.member-action {
  flex: 1; height: 62rpx; line-height: 62rpx; text-align: center;
  border-radius: 31rpx; background: var(--ys-bg); color: var(--ys-text-secondary); font-size: 24rpx;
}
.member-action--danger { color: var(--ys-danger); background: var(--ys-danger-soft); }
.bind-fab {
  position: fixed; left: 50%; bottom: calc(132rpx + env(safe-area-inset-bottom));
  transform: translateX(-50%);
  height: 72rpx; padding: 0 42rpx; line-height: 72rpx;
  border-radius: 36rpx; background: var(--ys-primary); color: #fff;
  font-size: 26rpx; font-weight: 700; box-shadow: 0 10rpx 24rpx rgba(22, 134, 90, 0.28);
  z-index: 50;
}
</style>
