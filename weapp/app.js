App({
  globalData: {
    // Windows 微信开发者工具通过公网地址连接 Linux 后端。
    // 正式发布时仍需替换为已备案的 HTTPS 域名。
    baseUrl: 'http://188.166.186.248:8081',
    cookie: wx.getStorageSync('libraryCookie') || ''
  }
})
