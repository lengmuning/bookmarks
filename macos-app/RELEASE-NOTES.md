## 2.2.1

- 将 iCloud 同步触发地址替换为自有主页 `https://bookmarks.ethtest.net/#icloud-sync`，并在 Safari 关闭时自动清理旧版遗留的 GitHub 阅读列表触发项（同步清理 iPhone、iPad 阅读列表）。
- 修复触发 iCloud 同步后打开 Safari 会自动展开左侧阅读列表侧边栏的问题：改为在临时空白窗口中执行触发并立即无痕关闭，保持原有窗口和启动会话侧边栏收起。
- Safari 在前台活跃时自动延后后台触发，切走或退出 Safari 后再静默上传（手动点“Upload Waiting Changes to iCloud”仍立即执行）。
