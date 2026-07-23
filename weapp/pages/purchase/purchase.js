const api = require('../../utils/request')
Page({
  data: { items: [], form: { bookName: '', author: '', publisher: '', isbn: '', reason: '' }, submitting: false },
  onShow() { this.load() },
  async load() { try { this.setData({ items: await api.request({ url: '/api/v1/purchases' }) || [] }) } catch (e) { api.showError(e) } },
  input(e) { this.setData({ ['form.' + e.currentTarget.dataset.field]: e.detail.value }) },
  async submit() {
    if (!this.data.form.bookName.trim()) return wx.showToast({ title: '请填写书名', icon: 'none' })
    if (!this.data.form.author.trim() && !this.data.form.reason.trim()) return wx.showToast({ title: '请填写作者或推荐理由', icon: 'none' })
    this.setData({ submitting: true })
    try { await api.request({ url: '/api/v1/purchases', method: 'POST', data: this.data.form }); wx.showToast({ title: '提交成功' }); this.setData({ form: { bookName: '', author: '', publisher: '', isbn: '', reason: '' } }); this.load() } catch (e) { api.showError(e) }
    finally { this.setData({ submitting: false }) }
  },
  withdraw(e) { wx.showModal({ title: '撤回荐购', content: '仅待审核的申请可以撤回，是否继续？', success: async r => { if (!r.confirm) return; try { await api.request({ url: '/api/v1/purchases/' + e.currentTarget.dataset.id, method: 'DELETE' }); wx.showToast({ title: '已撤回' }); this.load() } catch (err) { api.showError(err) } } }) }
})
