const api = require('../../utils/request')
const dateUtil = require('../../utils/date')
Page({
  data: { bookId: 0, book: {}, favorite: false, reviews: [], averageRating: 0, ratingCount: 0, score: 5, reviewContent: '' },
  onLoad(q) { this.setData({ bookId: Number(q.bookId) }); this.load() },
  async load() {
    try {
      const data = await api.request({ url: '/api/v1/books/' + this.data.bookId })
      data.reviews = (data.reviews || []).map(item => dateUtil.formatFields(item, ['reviewDate', 'createDate']))
      this.setData(data)
    } catch(e) { api.showError(e) }
  },
  async action(options, successText, reload) {
    try {
      await api.request(options)
      wx.showToast({ title: successText })
      if (reload) this.load()
    } catch(e) { api.showError(e) }
  },
  borrow() { this.action({ url: '/api/v1/lends', method: 'POST', data: { bookId: this.data.bookId } }, '借阅成功', true) },
  reserve() { this.action({ url: '/api/v1/reservations', method: 'POST', data: { bookId: this.data.bookId } }, '预约成功', false) },
  favorite() {
    const removing = this.data.favorite
    this.action({
      url: removing ? '/api/v1/favorites/' + this.data.bookId : '/api/v1/favorites',
      method: removing ? 'DELETE' : 'POST',
      data: removing ? {} : { bookId: this.data.bookId }
    }, removing ? '已取消收藏' : '收藏成功', true)
  },
  score(e) { this.setData({ score: e.detail.value }) },
  content(e) { this.setData({ reviewContent: e.detail.value }) },
  review() {
    this.action({
      url: '/api/v1/reviews',
      method: 'POST',
      data: { bookId: this.data.bookId, score: Number(this.data.score), content: this.data.reviewContent }
    }, '评论成功', true)
  }
})
