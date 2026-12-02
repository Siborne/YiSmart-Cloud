<template>
  <view class="ys-page ys-page--form">
    <nav-bar title="绑定家人" :is-show-back="true" />
    <view class="bind-hero">
      <view class="bind-icon">亲</view>
      <view class="bind-title">添加家人档案</view>
      <view class="bind-desc">请输入家人在机构登记的姓名与预留手机号，信息匹配后即可绑定。</view>
    </view>

    <view class="ys-section">
      <view class="field">
        <text class="field-label">家人姓名 <text class="required">*</text></text>
        <input v-model="form.elderName" class="ys-field" maxlength="20" placeholder="请输入家人真实姓名" />
      </view>
      <view class="field">
        <text class="field-label">档案预留手机号 <text class="required">*</text></text>
        <input v-model="form.phone" class="ys-field" type="number" maxlength="11" placeholder="请输入11位手机号" />
      </view>
      <view class="field field--last">
        <text class="field-label">与家人关系</text>
        <view class="relation-list">
          <view
            v-for="item in relations"
            :key="item"
            class="relation-item"
            :class="{ active: form.relation === item }"
            @tap="form.relation = item"
          >{{ item }}</view>
        </view>
      </view>
    </view>

    <view class="notice">
      <view class="notice-title">绑定说明</view>
      <view class="notice-line">1. 仅可绑定已入住且档案有效的老人。</view>
      <view class="notice-line">2. 姓名与手机号需与机构档案一致。</view>
      <view class="notice-line">3. 如需调整绑定关系，请联系机构工作人员。</view>
    </view>

    <view class="ys-bottom-bar">
      <button class="ys-btn-primary" :loading="submitting" @tap="submit">确认绑定</button>
    </view>
  </view>
</template>

<script setup>
import { computed, reactive, ref } from 'vue'
import { elderBinging } from '@/api/family'
import { requireLogin } from '@/utils/auth'

const relations = ['子女', '配偶', '亲属', '其他']
const submitting = ref(false)
const form = reactive({ elderName: '', phone: '', relation: '子女' })

const canSubmit = computed(() => {
  return Boolean(form.elderName.trim()) && /^1[3-9]\d{9}$/.test(form.phone)
})

async function submit() {
  if (!requireLogin('pages/family/binding')) return
  if (!form.elderName.trim()) {
    uni.showToast({ title: '请输入家人姓名', icon: 'none' })
    return
  }
  if (!/^1[3-9]\d{9}$/.test(form.phone)) {
    uni.showToast({ title: '请输入正确的手机号', icon: 'none' })
    return
  }
  if (!canSubmit.value) return
  submitting.value = true
  try {
    await elderBinging({
      elderName: form.elderName.trim(),
      phone: form.phone,
      relation: form.relation
    })
    uni.showToast({ title: '绑定成功', icon: 'none' })
    setTimeout(() => uni.navigateBack({ delta: 1 }), 400)
  } catch (e) {
    // request 层已提示
  } finally {
    submitting.value = false
  }
}
</script>

<style scoped>
.bind-hero { padding: 36rpx 40rpx 16rpx; }
.bind-icon {
  width: 84rpx; height: 84rpx; border-radius: 24rpx;
  background: linear-gradient(145deg, #76c79d, #16865a);
  color: #fff; font-size: 36rpx; font-weight: 700;
  display: flex; align-items: center; justify-content: center;
}
.bind-title { margin-top: 22rpx; font-size: 36rpx; font-weight: 800; }
.bind-desc { margin-top: 10rpx; color: var(--ys-text-muted); font-size: 24rpx; line-height: 1.6; }
.field { margin-bottom: 26rpx; }
.field--last { margin-bottom: 0; }
.field-label { display: block; margin-bottom: 12rpx; color: var(--ys-text-secondary); font-size: 26rpx; }
.required { color: var(--ys-danger); }
.relation-list { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12rpx; }
.relation-item {
  height: 72rpx; line-height: 72rpx; text-align: center;
  border-radius: 14rpx; background: var(--ys-bg); color: var(--ys-text-secondary); font-size: 25rpx;
  border: 2rpx solid transparent;
}
.relation-item.active {
  color: var(--ys-primary-dark); background: rgba(22, 134, 90, 0.08);
  border-color: rgba(22, 134, 90, 0.4); font-weight: 600;
}
.notice { margin: 24rpx 32rpx; color: var(--ys-text-muted); font-size: 23rpx; line-height: 1.8; }
.notice-title { color: var(--ys-text-secondary); font-weight: 600; margin-bottom: 8rpx; }
.notice-line { margin-top: 2rpx; }
</style>
