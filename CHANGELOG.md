# 版本记录

这里按公开 Git 历史梳理客户端与分发清单。文档补充不改变应用版本。

| 日期 | 版本 | 变化 |
|---|---|---|
| 2026-11-24 | [清单修订](https://github.com/Seul-SC/sync-todo/commit/f427318) | 将 Windows 和 Android 下载地址切换到 Gitee 的 1.2.2 发布文件。 |
| 2026-11-24 | [1.2.2](https://github.com/Seul-SC/sync-todo/releases/tag/v1.2.2) | 损坏缓存回退、开机自启时仅驻留托盘、键盘调整时间、默认更新通道迁往 Gitee。 |
| 2026-11-23 | [1.2.1](https://github.com/Seul-SC/sync-todo/releases/tag/v1.2.1) | 优先展示本地缓存，为网络探测和请求增加超时，避免启动时一直等待。 |
| 2026-11-21 | [1.2.0](https://github.com/Seul-SC/sync-todo/releases/tag/v1.2.0) | 增加记住登录和关于页，合并编辑流程，调整更新检查提示。 |
| 2026-11-19 | [1.1.0](https://github.com/Seul-SC/sync-todo/releases/tag/v1.1.0) | 首个公开版本。 |

复现发布客户端时可检出对应标签。检查分发地址时另看 [更新清单](update/version.json)，1.2.2 的清单修订晚于客户端标签。
