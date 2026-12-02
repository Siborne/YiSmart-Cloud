<template>
  <view class="ys-page">
    <nav-bar title="我的合同" :is-show-back="true" />
    <view v-if="loading" class="ys-section state">
      <view class="loading-dot" />
      <text class="ys-muted">正在加载合同</text>
    </view>
    <empty-page v-else-if="!list.length" text="暂无合同" hint="合同生成后会显示在这里" />
    <view v-else class="list">
      <view v-for="item in list" :key="item.id" class="contract-card">
        <view class="card-head">
          <view>
            <view class="contract-name">{{ item.contractName || '入住服务合同' }}</view>
            <view class="contract-no">{{ item.contractNumber || `合同 ${item.id}` }}</view>
          </view>
          <view class="ys-pill" :class="contractTone(item.status)">{{ contractStatusText(item.status) }}</view>
        </view>
        <view class="ys-row"><text class="ys-row__label">签约老人</text><text class="ys-row__value">{{ item.elderName || '--' }}</text></view>
        <view class="ys-row"><text class="ys-row__label">签约日期</text><text class="ys-row__value">{{ formatDate(item.signDate) }}</text></view>
        <view class="ys-row"><text class="ys-row__label">有效期</text><text class="ys-row__value">{{ formatDate(item.startDate) }} 至 {{ formatDate(item.endDate) }}</text></view>
        <view class="card-actions">
          <view class="action" @tap="openDetail(item)">查看详情</view>
          <view v-if="item.agreementPath" class="action action--primary" @tap="preview(item.agreementPath)">查看合同</view>
        </view>
      </view>
    </view>

    <view v-if="detailVisible" class="sheet-mask" @tap="detailVisible = false">
      <view class="sheet" @tap.stop>
        <view class="sheet-title">{{ detail.contractName || '合同详情' }}</view>
        <view class="ys-row"><text class="ys-row__label">合同编号</text><text class="ys-row__value">{{ detail.contractNumber || '--' }}</text></view>
        <view class="ys-row"><text class="ys-row__label">签约老人</text><text class="ys-row__value">{{ detail.elderName || '--' }}</text></view>
        <view class="ys-row"><text class="ys-row__label">丙方</text><text class="ys-row__value">{{ detail.thirdPartyName || '--' }}</text></view>
        <view class="ys-row"><text class="ys-row__label">丙方电话</text><text class="ys-row__value">{{ detail.thirdPartyPhone || '--' }}</text></view>
        <view class="ys-row"><text class="ys-row__label">开始日期</text><text class="ys-row__value">{{ formatDate(detail.startDate) }}</text></view>
        <view class="ys-row"><text class="ys-row__label">结束日期</text><text class="ys-row__value">{{ formatDate(detail.endDate) }}</text></view>
        <view class="ys-row"><text class="ys-row__label">合同状态</text><text class="ys-row__value">{{ contractStatusText(detail.status) }}</text></view>
        <view v-if="detail.agreementPath" class="sheet-primary" @tap="preview(detail.agreementPath)">打开合同文件</view>
        <view class="sheet-close" @tap="detailVisible = false">关闭</view>
      </view>
    </view>
  </view>
</template>

<script setup>
import { reactive, ref } from 'vue'
import { onShow } from '@dcloudio/uni-app'
import { getContractDetail, getContractList } from '@/api/contract'
import { baseUrl } from '@/utils/env'
import { contractStatusText, formatDate } from '@/utils/format'

const list = ref([])
const loading = ref(true)
const detail = reactive({})
const detailVisible = ref(false)

onShow(load)

async function load() {
  loading.value = true
  try {
    const res = await getContractList({ pageNum: 1, pageSize: 100 })
    list.value = Array.isArray(res.rows) ? res.rows : []
  } catch (e) {
    list.value = []
  } finally {
    loading.value = false
  }
}

function contractTone(status) {
  return { 0: 'ys-pill--pending', 1: 'ys-pill--success', 2: 'ys-pill--muted', 3: 'ys-pill--muted' }[Number(status)] || 'ys-pill--muted'
}

async function openDetail(item) {
  try {
    const res = await getContractDetail(item.id)
    Object.assign(detail, res.data || item)
    detailVisible.value = true
  } catch (e) {
    Object.assign(detail, item)
    detailVisible.value = true
  }
}

function preview(path) {
  if (!path) {
    uni.showToast({ title: '暂无合同文件', icon: 'none' })
    return
  }
  const url = /^https?:\/\//.test(path) ? path : `${baseUrl}${path.startsWith('/') ? '' : '/'}${path}`
  uni.downloadFile({
    url,
    success: (res) => {
      if (res.statusCode !== 200) {
        uni.showToast({ title: '合同下载失败', icon: 'none' })
        return
      }
      uni.openDocument({
        filePath: res.tempFilePath,
        showMenu: true,
        fail: () => uni.showToast({ title: '无法打开该文件', icon: 'none' })
      })
    },
    fail: () => uni.showToast({ title: '合同下载失败', icon: 'none' })
  })
}
</script>

<style scoped>
.state { display: flex; align-items: center; gap: 16rpx; }
.loading-dot { width: 16rpx; height: 16rpx; border-radius: 50%; background: var(--ys-primary); }
.list { padding: 4rpx 24rpx 32rpx; }
.contract-card { margin-bottom: 18rpx; padding: 24rpx; background: #fff; border-radius: var(--ys-radius-lg); box-shadow: var(--ys-shadow); border: 1rpx solid var(--ys-border); }
.card-head { display: flex; align-items: flex-start; justify-content: space-between; gap: 16rpx; margin-bottom: 12rpx; }
.contract-name { font-size: 30rpx; font-weight: 700; }
.contract-no { margin-top: 6rpx; color: var(--ys-text-muted); font-size: 22rpx; }
.card-actions { margin-top: 18rpx; padding-top: 16rpx; border-top: 1rpx solid var(--ys-border); display: flex; justify-content: flex-end; gap: 12rpx; }
.action { height: 58rpx; line-height: 58rpx; padding: 0 24rpx; border-radius: 29rpx; background: var(--ys-bg); color: var(--ys-text-secondary); font-size: 23rpx; }
.action--primary { color: #fff; background: var(--ys-primary); }
.sheet-mask { position: fixed; inset: 0; background: rgba(0, 0, 0, 0.45); z-index: 300; display: flex; align-items: flex-end; }
.sheet { width: 100%; padding: 32rpx 28rpx calc(24rpx + env(safe-area-inset-bottom)); background: #fff; border-radius: 28rpx 28rpx 0 0; }
.sheet-title { text-align: center; font-size: 32rpx; font-weight: 700; margin-bottom: 12rpx; }
.sheet-primary { margin-top: 24rpx; height: 84rpx; line-height: 84rpx; text-align: center; border-radius: 14rpx; background: var(--ys-primary); color: #fff; font-weight: 700; }
.sheet-close { margin-top: 14rpx; height: 82rpx; line-height: 82rpx; text-align: center; border-radius: 14rpx; background: var(--ys-bg); color: var(--ys-text-secondary); font-size: 27rpx; }
</style>
