#!/bin/bash

# 检查是否安装了 entr
if ! command -v entr &> /dev/null; then
    echo "正在安装依赖 entr (用于监听文件变化)..."
    brew install entr
fi

echo "🚀 开始监听文件变动 (按 Ctrl+C 停止)..."
echo "👉 只要你保存 Sources 目录下的 .swift 文件，App 就会自动重新编译并弹出"

# 监听 Sources 目录下的所有 .swift 文件
find Sources -name "*.swift" | entr -r sh -c '
    echo "\n🔄 检测到代码修改，正在重新编译..."
    
    # 执行增量编译
    xcodebuild -project GTD.xcodeproj -scheme GTD -destination "platform=macOS" -configuration Debug build | tail -5
    
    # 检查编译是否成功
    if [ ${PIPESTATUS[0]} -eq 0 ]; then
        echo "✅ 编译成功，启动应用..."
        open -a /Users/hikaru/Library/Developer/Xcode/DerivedData/GTD-afvyveuwcmfhzsajdhofokwtgyfy/Build/Products/Debug/GTD.app
    else
        echo "❌ 编译失败，请检查代码错误"
    fi
'
