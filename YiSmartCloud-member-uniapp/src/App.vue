<script>
export default {
  globalData: {
    footStatus: 0,
    router: ''
  },
  onLaunch() {},
  onShow() {},
  onHide() {}
}
</script>

<style>
page {
  --ys-primary: #16865a;
  --ys-primary-dark: #0f6b47;
  --ys-primary-light: #8fd7b4;
  --ys-primary-soft: #e8f5ee;
  --ys-primary-mist: #f3faf6;
  --ys-bg: #f2f6f3;
  --ys-card: #ffffff;
  --ys-text: #14251e;
  --ys-text-secondary: #4b6157;
  --ys-text-muted: #879a91;
  --ys-border: #e3ece6;
  --ys-danger: #dd524d;
  --ys-danger-soft: #fff0ef;
  --ys-success: #16865a;
  --ys-success-soft: #e8f5ee;
  --ys-warning-soft: #fff6e6;
  --ys-radius: 18rpx;
  --ys-radius-lg: 24rpx;
  --ys-shadow: 0 8rpx 28rpx rgba(20, 55, 40, 0.06);
  --ys-font-title: 34rpx;
  --ys-font-body: 28rpx;
  --ys-font-caption: 24rpx;
  background-color: var(--ys-bg);
  color: var(--ys-text);
  font-size: var(--ys-font-body);
  box-sizing: border-box;
  line-height: 1.5;
}

view,
text,
input,
textarea,
button {
  box-sizing: border-box;
}

button::after {
  border: none;
}

.main-page {
  min-height: 100vh;
  padding-bottom: 120rpx;
}

.section {
  margin: 20rpx;
  padding: 24rpx;
  background: var(--ys-card);
  border-radius: var(--ys-radius-lg);
  box-shadow: var(--ys-shadow);
}

.ys-page-tint {
  background-color: var(--ys-bg);
  min-height: 100vh;
}

.ys-card {
  background: var(--ys-card);
  border-radius: var(--ys-radius-lg);
  box-shadow: var(--ys-shadow);
  padding: 24rpx;
}

.ys-page {
  min-height: 100vh;
  padding-bottom: calc(128rpx + env(safe-area-inset-bottom));
}

.ys-page--form {
  padding-bottom: calc(168rpx + env(safe-area-inset-bottom));
}

.ys-section {
  margin: 20rpx 24rpx;
  padding: 28rpx;
  background: var(--ys-card);
  border-radius: var(--ys-radius-lg);
  box-shadow: var(--ys-shadow);
  border: 1rpx solid var(--ys-border);
}

.ys-section-title {
  display: flex;
  align-items: center;
  justify-content: space-between;
  font-size: 30rpx;
  font-weight: 700;
  color: var(--ys-text);
  margin-bottom: 20rpx;
}

.ys-muted { color: var(--ys-text-muted); }
.ys-secondary { color: var(--ys-text-secondary); }
.ys-primary { color: var(--ys-primary); }
.ys-danger { color: var(--ys-danger); }

.ys-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  min-height: 88rpx;
  border-bottom: 1rpx solid var(--ys-border);
  gap: 20rpx;
}
.ys-row:last-child { border-bottom: 0; }
.ys-row__label { color: var(--ys-text-secondary); font-size: 27rpx; flex-shrink: 0; }
.ys-row__value { color: var(--ys-text); font-size: 27rpx; text-align: right; word-break: break-all; }

.ys-pill {
  display: inline-flex;
  align-items: center;
  height: 44rpx;
  padding: 0 18rpx;
  border-radius: 22rpx;
  font-size: 22rpx;
  font-weight: 600;
}
.ys-pill--pending { color: #b26a00; background: #fff3df; }
.ys-pill--active { color: #0f6b47; background: #e8f5ee; }
.ys-pill--success { color: #0f6b47; background: #e8f5ee; }
.ys-pill--muted { color: #777; background: #f1f1f1; }
.ys-pill--danger { color: var(--ys-danger); background: var(--ys-danger-soft); }

.ys-bottom-bar {
  position: fixed;
  left: 0;
  right: 0;
  bottom: 0;
  padding: 16rpx 32rpx calc(16rpx + env(safe-area-inset-bottom));
  background: rgba(255, 255, 255, 0.98);
  border-top: 1rpx solid var(--ys-border);
  z-index: 90;
  display: flex;
  gap: 20rpx;
}
.ys-bottom-bar .ys-btn-primary,
.ys-bottom-bar .ys-btn-outline { flex: 1; }

.ys-btn-primary {
  height: 88rpx;
  line-height: 88rpx;
  border-radius: var(--ys-radius);
  background: linear-gradient(180deg, var(--ys-primary) 0%, var(--ys-primary-dark) 100%);
  color: #fff;
  font-size: 30rpx;
  font-weight: 600;
  box-shadow: 0 10rpx 24rpx rgba(22, 134, 90, 0.28);
  padding: 0;
  margin: 0;
}

.ys-btn-primary[disabled] {
  opacity: 0.45;
  box-shadow: none;
}

.ys-btn-outline {
  height: 88rpx;
  line-height: 88rpx;
  border-radius: var(--ys-radius);
  background: #fff;
  color: var(--ys-primary);
  font-size: 30rpx;
  font-weight: 600;
  border: 2rpx solid var(--ys-primary);
  padding: 0;
  margin: 0;
}

.ys-btn-ghost {
  height: 64rpx;
  line-height: 64rpx;
  border-radius: 999rpx;
  background: #fff;
  color: var(--ys-text-secondary);
  font-size: 26rpx;
  border: 2rpx solid var(--ys-border);
  padding: 0 28rpx;
  margin: 0;
}

.ys-btn-ghost--primary {
  color: var(--ys-primary);
  border-color: rgba(22, 134, 90, 0.35);
  background: rgba(22, 134, 90, 0.06);
}

.ys-btn-pill {
  height: 64rpx;
  line-height: 64rpx;
  border-radius: 999rpx;
  padding: 0 32rpx;
  font-size: 26rpx;
  font-weight: 600;
  margin: 0;
}

.ys-field {
  width: 100%;
  min-height: 88rpx;
  padding: 0 24rpx;
  background: #f7fbf8;
  border: 2rpx solid var(--ys-border);
  border-radius: var(--ys-radius);
  font-size: 28rpx;
  color: var(--ys-text);
}

.ys-field:focus {
  border-color: var(--ys-primary);
  background: #fff;
}

.ys-field-area {
  width: 100%;
  min-height: 200rpx;
  padding: 20rpx 24rpx;
  background: #f7fbf8;
  border: 2rpx solid var(--ys-border);
  border-radius: var(--ys-radius);
  font-size: 28rpx;
  color: var(--ys-text);
}

.ys-loading-wrap {
  min-height: 280rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 20rpx;
}

.ys-loading-dot {
  width: 14rpx;
  height: 14rpx;
  border-radius: 50%;
  background: var(--ys-primary);
  animation: ys-pulse 0.9s ease-in-out infinite alternate;
}

.ys-loading-text {
  font-size: var(--ys-font-caption);
  color: var(--ys-text-muted);
}

@keyframes ys-pulse {
  from {
    opacity: 0.35;
    transform: scale(0.85);
  }
  to {
    opacity: 1;
    transform: scale(1);
  }
}
</style>
