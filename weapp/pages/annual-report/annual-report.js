const api = require('../../utils/request')
Page({
  data: { year: new Date().getFullYear(), totalBorrowed: 0, categoryStats: [], monthlyStats: [], radarData: [], recommendBooks: [], history: [] },
  onLoad() { this.load() },
  async load(year) {
    try {
      const data = await api.request({ url: '/api/v1/annual-reports' + (year ? '?year=' + year : '') })
      const maxCategory = Math.max.apply(null, (data.categoryStats || []).map(x => Number(x.cnt) || 0).concat([1]))
      data.categoryStats = (data.categoryStats || []).map(x => Object.assign({}, x, { percent: Math.round((Number(x.cnt) || 0) * 100 / maxCategory) }))
      data.monthlyStats = (data.monthlyStats || []).map((count, index) => ({ month: index + 1, count }))
      this.setData(data)
    } catch (e) { api.showError(e) }
  },
  selectYear(e) { this.load(e.currentTarget.dataset.year) },
  openBook(e) { wx.navigateTo({ url: '/pages/book-detail/book-detail?bookId=' + e.currentTarget.dataset.id }) }
})
