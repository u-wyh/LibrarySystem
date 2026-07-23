const api = require('../../utils/request')
Page({
  data: { readerId: '', password: '', loading: false },
  onShow() {
    if (!getApp().globalData.cookie || this.checkingSession) return
    this.checkingSession = true
    api.request({ url: '/api/v1/me' })
      .then(() => wx.switchTab({ url: '/pages/home/home' }))
      .catch(() => {})
      .then(() => { this.checkingSession = false })
  },
  onReaderId(e) { this.setData({ readerId: e.detail.value }) },
  onPassword(e) { this.setData({ password: e.detail.value }) },
  register() {
    wx.navigateTo({ url: '/pages/register/register' })
  },
  async login() {
    if (!this.data.readerId || !this.data.password) return wx.showToast({ title: '请填写账号和密码', icon: 'none' })
    this.setData({ loading: true })
    try {
      await api.request({ url: '/api/v1/auth/login', method: 'POST', data: { readerId: Number(this.data.readerId), password: this.data.password } })
      wx.switchTab({ url: '/pages/home/home' })
    } catch (e) { api.showError(e) }
    finally { this.setData({ loading: false }) }
  }
})
