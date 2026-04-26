# GTD — Getting Things Done

一个基于 David Allen 的 GTD 方法论构建的 macOS 原生桌面应用。

## 技术栈

- **Swift 6** + **SwiftUI**
- **SwiftData** 持久化
- **XcodeGen** 项目管理
- macOS 14.0+

## 功能

- 📥 **收集箱** — 快速捕获想法和待办事项
- ⭐ **今天** — 查看今日到期和逾期的任务
- ⚡ **下一步行动** — 按上下文筛选可执行的任务
- 📁 **项目管理** — 组织多步骤工作
- ⏳ **等待中** — 追踪委派他人的事项
- ✨ **将来/也许** — 储存未来的想法

## 开发

```bash
# 安装 XcodeGen
brew install xcodegen

# 生成 Xcode 项目
xcodegen generate

# 打开项目
open GTD.xcodeproj
```

## 快捷键

| 快捷键 | 功能 |
|--------|------|
| ⌘N | 新建任务 |
| ⌘, | 打开设置 |
