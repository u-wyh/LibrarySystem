const api = require('../../utils/request')
Page({
  data: { keyword: '', books: [] },
  onShow() { this.search() },
  input(e) { this.setData({ keyword: e.detail.value }) },
  async search() {
    try { this.setData({ books: await api.request({ url: '/api/v1/books?keyword=' + encodeURIComponent(this.data.keyword) }) || [] }) }
    catch (e) { api.showError(e) }
  },
  open(e) { wx.navigateTo({ url: '/pages/book-detail/book-detail?bookId=' + e.currentTarget.dataset.id }) }
})
