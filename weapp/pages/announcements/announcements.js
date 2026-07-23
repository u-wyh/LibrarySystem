const api = require('../../utils/request')
const dateUtil = require('../../utils/date')
Page({
  data: { items: [] },
  onShow() { this.load() },
  async load() {
    try {
      const items = await api.request({ url: '/api/v1/announcements' }) || []
      this.setData({ items: items.map(item => dateUtil.formatFields(item, ['publishTime', 'updateTime'])) })
    } catch (e) { api.showError(e) }
  },
  open(e) { wx.navigateTo({ url: '/pages/announcement-detail/announcement-detail?announcementId=' + e.currentTarget.dataset.id }) }
})
