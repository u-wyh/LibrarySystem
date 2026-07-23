const api = require('../../utils/request')
const dateUtil = require('../../utils/date')
Page({
  data: { items: [] },
  onShow() { this.load() },
  async load() {
    try {
      const items = await api.request({ url: '/api/v1/reservations' }) || []
      this.setData({ items: items.map(item => dateUtil.formatFields(
        item, ['resvDate', 'reserveDate', 'createTime', 'lockExpire', 'finishDate']
      )) })
    } catch (e) { api.showError(e) }
  },
  cancel(e) {
    const id = e.currentTarget.dataset.id
    wx.showModal({ title: '取消预约', content: '确定取消这条预约吗？', success: async r => {
      if (!r.confirm) return
      try { await api.request({ url: '/api/v1/reservations/' + id, method: 'DELETE' }); wx.showToast({ title: '已取消预约' }); this.load() } catch (err) { api.showError(err) }
    } })
  },
  openBook(e) { wx.navigateTo({ url: '/pages/book-detail/book-detail?bookId=' + e.currentTarget.dataset.id }) }
})
