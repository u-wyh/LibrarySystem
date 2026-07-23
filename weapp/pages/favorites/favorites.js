const api = require('../../utils/request')
Page({
  data: { items: [] },
  onShow() { this.load() },
  async load() { try { this.setData({ items: await api.request({ url: '/api/v1/favorites' }) || [] }) } catch (e) { api.showError(e) } },
  openBook(e) { wx.navigateTo({ url: '/pages/book-detail/book-detail?bookId=' + e.currentTarget.dataset.id }) },
  async remove(e) { try { await api.request({ url: '/api/v1/favorites/' + e.currentTarget.dataset.id, method: 'DELETE' }); wx.showToast({ title: '已取消收藏' }); this.load() } catch (err) { api.showError(err) } }
})
