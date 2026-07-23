const api = require('../../utils/request')
Page({
  data: { oldPassword: '', newPassword: '', confirmPassword: '', saving: false },
  input(e) { this.setData({ [e.currentTarget.dataset.field]: e.detail.value }) },
  async save() {
    if (!this.data.oldPassword || !this.data.newPassword) return wx.showToast({ title: '请完整填写密码', icon: 'none' })
    if (this.data.newPassword !== this.data.confirmPassword) return wx.showToast({ title: '两次新密码不一致', icon: 'none' })
    this.setData({ saving: true })
    try { await api.request({ url: '/api/v1/password', method: 'PUT', data: this.data }); wx.showToast({ title: '修改成功' }); this.setData({ oldPassword: '', newPassword: '', confirmPassword: '' }) } catch (e) { api.showError(e) } finally { this.setData({ saving: false }) }
  }
})
