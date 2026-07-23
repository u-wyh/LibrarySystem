const api = require('../../utils/request')
Page({
  data: { input: '', loading: false, messages: [{ role: 'assistant', text: '你好！我是小图。你可以让我找书、推荐图书，也可以询问借阅和收藏情况。' }], presets: ['推荐几本书', '我借了哪些书', '我收藏了哪些书', '我想学习操作系统'] },
  input(e) { this.setData({ input: e.detail.value }) },
  preset(e) { this.setData({ input: e.currentTarget.dataset.text }, () => this.send()) },
  async send() {
    const text = this.data.input.trim(); if (!text || this.data.loading) return
    const messages = this.data.messages.concat([{ role: 'user', text }]); this.setData({ input: '', loading: true, messages })
    try {
      const data = await api.request({ url: '/api/v1/ai/chat', method: 'POST', data: { message: text } })
      this.setData({ messages: this.data.messages.concat([{ role: 'assistant', text: data.reply || data.message || '已完成查询', books: data.books || [] }]) })
    } catch (e) { this.setData({ messages: this.data.messages.concat([{ role: 'assistant', text: '暂时无法回答：' + (e.message || '服务异常') }]) }) }
    finally { this.setData({ loading: false }); setTimeout(() => wx.pageScrollTo({ scrollTop: 99999, duration: 200 }), 50) }
  },
  openBook(e) { wx.navigateTo({ url: '/pages/book-detail/book-detail?bookId=' + e.currentTarget.dataset.id }) }
})
