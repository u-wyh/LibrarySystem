const api = require('../../utils/request')
Page({
  data: { type: 'hot', types: [{ key: 'hot', name: '综合榜' }, { key: 'borrow', name: '借阅榜' }, { key: 'favorite', name: '收藏榜' }, { key: 'rating', name: '评分榜' }], items: [] },
  onLoad() { this.load() },
  async load() { try { const data = await api.request({ url: '/api/v1/rankings?type=' + this.data.type }); this.setData({ type: data.type, items: data.items || [] }) } catch (e) { api.showError(e) } },
  select(e) { this.setData({ type: e.currentTarget.dataset.type }, () => this.load()) },
  openBook(e) { wx.navigateTo({ url: '/pages/book-detail/book-detail?bookId=' + e.currentTarget.dataset.id }) }
})
