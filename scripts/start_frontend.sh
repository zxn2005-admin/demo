#!/bin/bash
# 前端启动脚本

echo "========================================"
echo " 待办事项管理系统 - 前端启动脚本"
echo "========================================"

# 检查Node.js
if ! command -v node &> /dev/null; then
    echo "❌ 错误：未找到Node.js，请安装Node.js 16+"
    exit 1
fi

NODE_VERSION=$(node -v | cut -d 'v' -f 2 | cut -d '.' -f 1)
if [ "$NODE_VERSION" -lt 16 ]; then
    echo "⚠️  警告：Node.js版本为 $NODE_VERSION，建议使用Node.js 16+"
fi

# 检查npm
if ! command -v npm &> /dev/null; then
    echo "❌ 错误：未找到npm，请重新安装Node.js"
    exit 1
fi

cd "$(dirname "$0")/../frontend" || exit 1

echo ""
echo "📦 正在安装前端依赖..."
if [ ! -d "node_modules" ]; then
    npm install
fi

echo ""
echo "🚀 正在启动前端开发服务器..."
echo "   服务地址：http://localhost:3000"
echo ""
echo "   按 Ctrl+C 停止服务"
echo "========================================"

npm run dev