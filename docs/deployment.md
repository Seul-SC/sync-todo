# 用新的 Supabase 实例部署

本指南以 1.2.2 的空库部署为目标，不需要原服务账号、旧域名或旧服务器磁盘。预编译客户端可能指向原服务，请从源码构建自己的客户端。以下步骤供自建环境验证，尚未做全新服务器端到端演练。

## 1. 选择后端

已有独立 Supabase 项目可跳到第 2 步。自托管可按 [官方 Docker 指南](https://supabase.com/docs/guides/self-hosting/docker) 部署。本文参考[这份固定版本的 Compose 模板](https://github.com/supabase/supabase/tree/e2b0cf841fd5201ca53590989fb8141e31e882ed/docker)。先检查上游更新与安全修复，再决定实际使用的版本。

- 准备 Docker Engine、Compose v2 和 OpenSSL。在独立私有目录复制官方 docker 目录与 .env.example，按官方指南生成全新密钥和管理密码。生成工具可能在终端输出敏感值，避免写入公开构建日志。
- 设置 SUPABASE_PUBLIC_URL、API_EXTERNAL_URL、SITE_URL 和允许的认证回跳地址。确保客户端能访问 HTTPS 网关，反向代理支持 Realtime 的 WebSocket 升级。手机上的 localhost 指手机自身。
- 限制数据库、连接池和管理界面的访问范围。只对外提供客户端需要的接口。检查邮件确认策略，测试可用管理员创建的两个独立账号。
- 在实际 Compose 目录运行 docker compose config --quiet、docker compose up -d 和 docker compose ps。确认数据库、认证、REST、Realtime 和网关就绪。先核对服务名，模板变化时以实际配置为准。

## 2. 初始化数据库

只在专用空项目上执行 [schema.sql](../supabase/schema.sql)，然后运行 [verify.sql](../supabase/verify.sql)。可在有权限的 SQL 编辑器中依次执行。自托管时也可从本仓库根目录在 Bash 中运行以下命令，先把路径改成你自己的 Compose 文件。这里假定数据库服务名为 db。

~~~bash
set -e
STACK=/path/to/docker/docker-compose.yml
docker compose -f "$STACK" exec -T db psql -X -U postgres -d postgres -v ON_ERROR_STOP=1 --single-transaction < supabase/schema.sql
docker compose -f "$STACK" exec -T db psql -X -U postgres -d postgres -v ON_ERROR_STOP=1 < supabase/verify.sql
~~~

验收脚本只读元数据，检查五张表、行级策略、Realtime 发布、时间戳保护和函数。期望五条 Checked 提示，末尾 ROLLBACK 是正常退出。若缺少 supabase_realtime 发布，检查平台的发布设置和对应表。策略存在不能代替跨账号验证。

旧版迁移另见 [migration_v2.sql](../supabase/migration_v2.sql)。升级已有实例前备份并在副本演练。新项目不需要串行执行所有历史脚本。

## 3. 构建与分发

按 [README](../README.md) 准备 Flutter 环境。在 lib/config.dart 中只填新实例的 HTTPS 根地址和客户端可公开的 publishable 或 anon key。管理员密钥不能进入应用。检查默认[更新清单地址](../lib/services/settings_service.dart)，分叉项目应改用自己的清单及安装包。

~~~sh
flutter pub get
flutter analyze
flutter test
flutter run -d windows
~~~

实机调试完成后再打包。Windows 安装包入口为 [Inno Setup 脚本](../installer/sync_todo.iss)。[Android 工程](../android/app/build.gradle.kts) 的 release 构建当前使用调试签名，正式分发前应配置自己的发布签名，妥善保管密钥。先发布并核验两端安装包，再更新 [version.json](../update/version.json)。默认更新流程不依赖 Supabase Storage 的安装包桶。

## 4. 验收

使用虚构记录。账号 A 登录两端，账号 B 用于验证隔离。

| 操作 | 期望 |
|---|---|
| 电脑创建临近提醒，手机完成 | 电脑刷新后不再提醒 |
| 只关闭一次提醒，再测试稍后提醒 | 关闭只影响本机，推迟 10 分钟应同步 |
| 断网重启、编辑、重连 | 先显示缓存，联网后两端收敛 |
| 移动笔记、关联待办、删除并恢复 | 文件夹、关联与回收站状态一致 |
| 用 B 尝试读取和修改 A 的测试记录 | 看不到记录，不能改动 A 的数据 |

记录实际结果。异常时按[排障指南](troubleshooting.md)逐层检查。
