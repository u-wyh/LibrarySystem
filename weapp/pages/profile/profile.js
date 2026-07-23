const api = require('../../utils/request')
const dateUtil = require('../../utils/date')
Page({
  data: { reader: {}, interest: {}, categoryStats: [], authorStats: [], form: {}, sexes: ['男', '女'], sexIndex: 0, saving: false },
  onShow() { this.load() },
  async load() {
    try {
      const data = await api.request({ url: '/api/v1/profile' }); const reader = data.reader || {}
      const birth = dateUtil.formatDate(reader.birth)
      const categoryStats = (data.categoryStats || []).map(item => ({
        name: item.name || '未分类',
        count: item.value || item.cnt || 0
      }))
      this.setData({ reader, interest: data.interest || {}, categoryStats, authorStats: data.authorStats || [], form: { name: reader.name || '', sex: reader.sex || '男', birth, address: reader.address || '', readerNo: reader.readerNo || '' }, sexIndex: reader.sex === '女' ? 1 : 0 })
    } catch (e) { api.showError(e) }
  },
  input(e) { this.setData({ ['form.' + e.currentTarget.dataset.field]: e.detail.value }) },
  sexChange(e) { const index = Number(e.detail.value); this.setData({ sexIndex: index, 'form.sex': this.data.sexes[index] }) },
  birthChange(e) { this.setData({ 'form.birth': e.detail.value }) },
  async save() { this.setData({ saving: true }); try { await api.request({ url: '/api/v1/profile', method: 'PUT', data: this.data.form }); wx.showToast({ title: '保存成功' }); this.load() } catch (e) { api.showError(e) } finally { this.setData({ saving: false }) } }
})
