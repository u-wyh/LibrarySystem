App({
  globalData: {
    // 手机和电脑需连接同一 Wi-Fi；电脑 IP 变化后要同步修改这里。
    // 正式发布时必须改成已备案的 HTTPS 域名。
    baseUrl: 'http://192.168.0.109:8081',
    cookie: wx.getStorageSync('libraryCookie') || ''
  }
})
