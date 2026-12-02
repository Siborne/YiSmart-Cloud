<template>
  <view class="ys-page intro-page">
    <nav-bar title="机构介绍" :is-show-back="true" />
    <view class="intro-hero">
      <image class="hero-img" src="/static/map.jpg" mode="aspectFill" />
      <view class="hero-overlay">
        <view class="org-name">颐智云养老服务中心</view>
        <view class="org-address">专业照护 · 温馨陪伴 · 家人安心</view>
      </view>
    </view>

    <view class="ys-section">
      <view class="ys-section-title">机构概况</view>
      <view class="info-grid">
        <view v-for="item in facts" :key="item.label" class="info-item">
          <view class="info-label">{{ item.label }}</view>
          <view class="info-value">{{ item.value }}</view>
        </view>
      </view>
    </view>

    <view class="ys-section">
      <view class="ys-section-title">服务特色</view>
      <view v-for="item in features" :key="item.title" class="feature-item">
        <view class="feature-index">{{ item.index }}</view>
        <view class="feature-copy">
          <view class="feature-title">{{ item.title }}</view>
          <view class="feature-desc">{{ item.desc }}</view>
        </view>
      </view>
    </view>

    <view class="ys-section">
      <view class="ys-section-title">环境展示</view>
      <view class="gallery">
        <image v-for="img in gallery" :key="img" :src="img" mode="aspectFill" />
      </view>
    </view>

    <view class="ys-bottom-bar">
      <button class="ys-btn-outline" @tap="toAppointment">预约参观</button>
      <button class="ys-btn-primary" @tap="handlePhone">致电咨询</button>
    </view>
    <uni-phone ref="phoneRef" />
  </view>
</template>

<script setup>
import { ref } from 'vue'

const phoneRef = ref(null)
const gallery = ['/static/pic-01.png', '/static/pic-02.png', '/static/pic-03.png']
const facts = [
  { label: '机构类型', value: '护理型养老机构' },
  { label: '占地面积', value: '50,000 平方米' },
  { label: '床位数量', value: '500 张' },
  { label: '营业时间', value: '08:00 - 18:00' },
  { label: '收住对象', value: '自理 / 半失能 / 失能老人' },
  { label: '服务宗旨', value: '尊重、专业、陪伴' }
]
const features = [
  { index: '01', title: '专业护理团队', desc: '持证护理人员提供日常生活照护与健康监测。' },
  { index: '02', title: '家属透明参与', desc: '家属可随时查看健康数据、账单与服务记录。' },
  { index: '03', title: '丰富日常活动', desc: '组织文娱、康复与社交活动，保持生活活力。' }
]

function handlePhone() {
  phoneRef.value?.popup?.open?.()
}

function toAppointment() {
  uni.navigateTo({ url: '/pages/subPages/appointment/index?type=0' })
}
</script>

<style scoped>
.intro-page { padding-bottom: calc(150rpx + env(safe-area-inset-bottom)); }
.intro-hero { position: relative; height: 360rpx; }
.hero-img { width: 100%; height: 100%; }
.hero-overlay {
  position: absolute; left: 0; right: 0; bottom: 0;
  padding: 80rpx 28rpx 28rpx;
  background: linear-gradient(180deg, transparent, rgba(0, 0, 0, 0.62));
}
.org-name { color: #fff; font-size: 38rpx; font-weight: 800; }
.org-address { margin-top: 8rpx; color: rgba(255, 255, 255, 0.82); font-size: 23rpx; }
.info-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16rpx; }
.info-item { padding: 18rpx; border-radius: 14rpx; background: var(--ys-bg); }
.info-label { color: var(--ys-text-muted); font-size: 22rpx; }
.info-value { margin-top: 6rpx; font-size: 26rpx; font-weight: 600; line-height: 1.4; }
.feature-item { display: flex; gap: 16rpx; padding: 16rpx 0; border-bottom: 1rpx solid var(--ys-border); }
.feature-item:last-child { border-bottom: 0; }
.feature-index { color: var(--ys-primary); font-size: 24rpx; font-weight: 800; padding-top: 2rpx; }
.feature-title { font-size: 28rpx; font-weight: 700; }
.feature-desc { margin-top: 6rpx; color: var(--ys-text-muted); font-size: 23rpx; line-height: 1.6; }
.gallery { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10rpx; }
.gallery image { width: 100%; height: 150rpx; border-radius: 12rpx; }
</style>
