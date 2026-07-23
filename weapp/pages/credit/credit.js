const api = require('../../utils/request')
const dateUtil = require('../../utils/date')
Page({
  data: { info: {}, borrowLimit: 0, borrowDays: 0, minCreditScore: 0, finePerDay: 0, hasPermission: false, overdueItems: [], events: [] },
  onShow() { this.load() },
  async load() {
    try {
      const data = await api.request({ url: '/api/v1/credit' })
      data.overdueItems = (data.overdueItems || []).map(item => dateUtil.formatFields(item, ['lendDate', 'backDate']))
      data.events = (data.events || []).map(item => dateUtil.formatFields(item, ['time', 'date']))
      this.setData(data)
    } catch (e) { api.showError(e) }
  }
})
