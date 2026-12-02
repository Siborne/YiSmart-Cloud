export function formatDateTime(value) {
  if (!value) return '--'
  return String(value).replace('T', ' ').slice(0, 16)
}

export function formatDate(value) {
  if (!value) return '--'
  return String(value).replace('T', ' ').slice(0, 10)
}

export function money(value) {
  return Number(value || 0).toFixed(2)
}

export function nameInitial(name) {
  const text = String(name || '家').trim()
  return text ? text.slice(0, 1) : '家'
}

export function orderStatusText(status) {
  return {
    0: '待支付',
    1: '待履约',
    2: '已取消',
    3: '已退款',
    4: '已完成'
  }[Number(status)] || '未知'
}

export function billStatusText(status) {
  return Number(status) === 1 ? '已支付' : '待支付'
}

export function billTypeText(type) {
  return {
    1: '护理费',
    2: '床位费',
    3: '餐饮费',
    4: '其他'
  }[Number(type)] || '费用'
}

export function contractStatusText(status) {
  return {
    0: '未生效',
    1: '已生效',
    2: '已过期',
    3: '已失效'
  }[Number(status)] || '未知'
}

export function reservationStatusText(status) {
  return {
    0: '待报道',
    1: '已完成',
    2: '已取消',
    3: '已过期'
  }[Number(status)] || '未知'
}
