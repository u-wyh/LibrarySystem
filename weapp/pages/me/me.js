const api = require('../../utils/request')
Page({
  data: { reader: {}, avatarName: '读', credit: {}, lends: [], reservations: [], favorites: [] },
  onShow() { this.load() },
  async load() { try { const r = await Promise.all(['/api/v1/me','/api/v1/lends','/api/v1/reservations','/api/v1/favorites'].map(url => api.request({url}))); const reader=r[0].reader||{}; this.setData({reader, avatarName:reader.name ? reader.name.substring(0,1) : '读', credit:r[0].credit||{}, lends:r[1]||[], reservations:r[2]||[], favorites:r[3]||[]}) } catch(e) { api.showError(e) } },
  go(e) { wx.navigateTo({ url: e.currentTarget.dataset.url }) },
  async logout() { try { await api.request({url:'/api/v1/auth/logout', method:'POST'}) } catch(e) {} api.clearSession(); wx.reLaunch({url:'/pages/login/login'}) }
})
