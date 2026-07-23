const api = require('../../utils/request')
const dateUtil = require('../../utils/date')
Page({
  data: { reader: {}, credit: {}, recommendations: [], recommendedBooks: [], announcements: [], annualSummary: {}, unreadCount: 0 },
  onShow() { this.load() },
  async load() {
    try {
      const data = await api.request({ url: '/api/v1/home' })
      this.setData({
        reader: data.reader || {}, credit: data.credit || {},
        recommendations: data.personalizedBooks || [], recommendedBooks: data.recommendedBooks || [],
        announcements: (data.announcements || []).map(item => dateUtil.formatFields(item, ['publishTime', 'updateTime'])),
        annualSummary: data.annualSummary || {},
        unreadCount: data.unreadCount || 0
      })
    } catch (e) { api.showError(e) }
  },
  openBook(e) { wx.navigateTo({ url: '/pages/book-detail/book-detail?bookId=' + e.currentTarget.dataset.id }) },
  openAnnouncement(e) { wx.navigateTo({ url: '/pages/announcement-detail/announcement-detail?announcementId=' + e.currentTarget.dataset.id }) },
  go(e) { wx.navigateTo({ url: e.currentTarget.dataset.url }) }
})
