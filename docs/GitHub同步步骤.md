# 同步到 GitHub 的操作步骤

Gitee 仓库已公开，GitHub 可以直接从公开地址导入，**不需要 token、不需要命令行**。

## 方法：GitHub 官方导入（推荐，约 30 秒）

1. 登录 GitHub，打开：`https://github.com/new/import`
   （或点右上角 `+` → **Import repository**）
2. 「Your old repository's clone URL」填：
   ```
   https://gitee.com/leadalltheway/turn-off-screen.git
   ```
3. Owner 选你自己的账号，Repository Name 填 `turn-off-screen`
4. 可见性选 **Public**
5. 点 **Begin Import**，等几十秒，完成

导入会把 Gitee 上的全部文件和提交历史一起搬过去。

## 完成后验证

打开 `https://github.com/<你的用户名>/turn-off-screen`，确认根目录能看到 `README.md`、`install.bat`、`dist/一键安装.bat` 等文件。

## 备选：Gitee 仓库镜像（持续自动同步）

如果以后改了 Gitee、希望 GitHub 自动跟着更新：

1. 进 `https://gitee.com/leadalltheway/turn-off-screen` → **管理** → **仓库镜像管理** → **添加镜像**
2. 镜像方向选 **Push**（Gitee → GitHub）
3. 目标填 GitHub 仓库地址，令牌填 GitHub 私人令牌（需 `repo` 权限）
4. 保存后，每次往 Gitee 提交会自动推到 GitHub

注：这个工具代码已稳定，一次性导入通常够用；镜像适合后续还会频繁更新的项目。

## 为什么我不能代你完成

本机没有 GitHub 连接器、没有 GitHub CLI、也没有任何 GitHub 登录凭据。导入必须在你登录 GitHub 的状态下操作——账号密码只能你自己输入。上面这套步骤是绕开 token 的最短路径。
