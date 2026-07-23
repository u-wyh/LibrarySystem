const api = require('../../utils/request')
const dateUtil = require('../../utils/date')
Page({
  data: { type: 'all', unreadCount: 0, items: [], types: [{ key: 'all', name: '全部' }, { key: 'OVERDUE_REMIND', name: '到期提醒' }, { key: 'PICKUP_NOTICE', name: '取书通知' }, { key: 'SYSTEM', name: '系统消息' }, { key: 'SUGGEST', name: '荐购消息' }] },
  onShow() { this.load() },
  async load() {
    try {
      const data = await api.request({ url: '/api/v1/messages?type=' + this.data.type })
      const items = (data.items || []).map(item => dateUtil.formatFields(item, ['createDate']))
      this.setData({ items, unreadCount: data.unreadCount || 0 })
    } catch (e) { api.showError(e) }
  },
  select(e) { this.setData({ type: e.currentTarget.dataset.type }, () => this.load()) },
  async read(e) { if (Number(e.currentTarget.dataset.read) === 1) return; try { await api.request({ url: '/api/v1/messages/' + e.currentTarget.dataset.id + '/read', method: 'POST' }); this.load() } catch (err) { api.showError(err) } },
  async readAll() { try { await api.request({ url: '/api/v1/messages/read-all', method: 'POST' }); wx.showToast({ title: '全部已读' }); this.load() } catch (e) { api.showError(e) } },
  remove(e) { wx.showModal({ title: '删除消息', content: '删除后不能恢复，确定继续吗？', success: async r => { if (!r.confirm) return; try { await api.request({ url: '/api/v1/messages/' + e.currentTarget.dataset.id, method: 'DELETE' }); wx.showToast({ title: '已删除' }); this.load() } catch (err) { api.showError(err) } } }) }
})
