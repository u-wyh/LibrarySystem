const api = require('../../utils/request')
const dateUtil = require('../../utils/date')

Page({
  data: { announcementId: 0, announcement: {} },
  onLoad(query) {
    this.setData({ announcementId: Number(query.announcementId) })
    this.load()
  },
  async load() {
    try {
      const announcement = await api.request({
        url: '/api/v1/announcements/' + this.data.announcementId
      })
      this.setData({ announcement: dateUtil.formatFields(announcement, ['publishTime', 'updateTime']) })
    } catch (error) {
      api.showError(error)
    }
  }
})
