function request(options) {
  const app = getApp()
  return new Promise((resolve, reject) => {
    wx.request({
      url: app.globalData.baseUrl + options.url,
      method: options.method || 'GET',
      data: options.data || {},
      header: Object.assign({
        'content-type': 'application/json',
        'Cookie': app.globalData.cookie || ''
      }, options.header || {}),
      success(res) {
        const setCookie = res.header['Set-Cookie'] || res.header['set-cookie']
        if (setCookie) {
          const cookieText = Array.isArray(setCookie) ? setCookie[0] : setCookie
          app.globalData.cookie = cookieText.split(';')[0]
          wx.setStorageSync('libraryCookie', app.globalData.cookie)
        }
        if (res.statusCode === 401 || (res.data && res.data.code === 401)) {
          app.globalData.cookie = ''
          wx.removeStorageSync('libraryCookie')
          wx.reLaunch({ url: '/pages/login/login' })
          reject(new Error('请先登录'))
          return
        }
        if (res.data && res.data.code === 0) resolve(res.data.data)
        else reject(new Error((res.data && res.data.message) || '请求失败'))
      },
      fail: reject
    })
  })
}

function showError(error) {
  const detail = (error && (error.message || error.errMsg)) || ''
  console.error('[Library API 请求失败]', error)

  let message = detail || '网络异常'
  if (/timeout/i.test(detail)) {
    message = '连接服务器超时，请检查手机和电脑网络'
  } else if (/url not in domain list|合法域名/i.test(detail)) {
    message = '请求地址未通过域名校验，请关闭合法域名校验'
  } else if (/connection refused|connect error|failed to connect/i.test(detail)) {
    message = '无法连接本地服务器，请确认 Java 服务已启动'
  } else if (/request:fail/i.test(detail)) {
    message = detail.replace(/^request:fail\s*/i, '') || '无法连接服务器'
  }

  wx.showModal({
    title: '请求失败',
    content: message,
    showCancel: false,
    confirmText: '知道了'
  })
}

function clearSession() {
  const app = getApp()
  app.globalData.cookie = ''
  wx.removeStorageSync('libraryCookie')
}

module.exports = { request, showError, clearSession }
