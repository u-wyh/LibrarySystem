const api = require('../../utils/request')
const dateUtil = require('../../utils/date')
Page({
  data: { items: [] },
  onShow() { this.load() },
  async load() {
    try {
      const items = await api.request({ url: '/api/v1/lends' }) || []
      this.setData({ items: items.map(item => dateUtil.formatFields(item, ['lendDate', 'backDate'])) })
    } catch (e) { api.showError(e) }
  },
  returnBook(e) {
    const bookId = e.currentTarget.dataset.id
    wx.showModal({ title: '确认还书', content: '确定归还这本图书吗？', success: async r => {
      if (!r.confirm) return
      try { await api.request({ url: '/api/v1/lends/' + bookId + '/return', method: 'POST' }); wx.showToast({ title: '还书成功' }); this.load() } catch (err) { api.showError(err) }
    } })
  },
  openBook(e) { wx.navigateTo({ url: '/pages/book-detail/book-detail?bookId=' + e.currentTarget.dataset.id }) }
})
