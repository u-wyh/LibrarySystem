const api = require('../../utils/request')

function formatToday() {
  const date = new Date()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  return `${date.getFullYear()}-${month}-${day}`
}

Page({
  data: {
    name: '',
    sexOptions: ['男', '女'],
    sexIndex: 0,
    birth: '',
    today: formatToday(),
    address: '',
    readerNo: '',
    password: '',
    confirmPassword: '',
    loading: false
  },
  onInput(e) {
    this.setData({ [e.currentTarget.dataset.field]: e.detail.value })
  },
  onSexChange(e) {
    this.setData({ sexIndex: Number(e.detail.value) })
  },
  onBirthChange(e) {
    this.setData({ birth: e.detail.value })
  },
  back() {
    wx.navigateBack()
  },
  async submit() {
    const data = this.data
    if (!data.name.trim() || !data.birth || !data.address.trim() || !data.readerNo || !data.password || !data.confirmPassword) {
      return wx.showToast({ title: '请完整填写注册信息', icon: 'none' })
    }
    if (!/^[01]\d{7}$/.test(data.readerNo)) {
      return wx.showToast({ title: '学号或工号格式不正确', icon: 'none' })
    }
    if (data.password.length < 6) {
      return wx.showToast({ title: '密码至少 6 位', icon: 'none' })
    }
    if (data.password !== data.confirmPassword) {
      return wx.showToast({ title: '两次输入的密码不一致', icon: 'none' })
    }

    this.setData({ loading: true })
    try {
      const result = await api.request({
        url: '/api/v1/auth/register',
        method: 'POST',
        data: {
          name: data.name.trim(),
          sex: data.sexOptions[data.sexIndex],
          birth: data.birth,
          address: data.address.trim(),
          readerNo: data.readerNo,
          password: data.password
        }
      })
      await new Promise(resolve => {
        wx.showModal({
          title: '注册成功',
          content: `你的登录账号是 ${result.readerId}，请妥善保存`,
          showCancel: false,
          confirmText: '返回登录',
          success: resolve
        })
      })
      wx.navigateBack()
    } catch (e) {
      api.showError(e)
    } finally {
      this.setData({ loading: false })
    }
  }
})
