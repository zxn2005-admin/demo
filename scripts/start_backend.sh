#!/bin/bash
# 后端启动脚本

echo "========================================"
echo " 待办事项管理系统 - 后端启动脚本"
echo "========================================"

# 检查Java版本
if ! command -v java &> /dev/null; then
    echo "❌ 错误：未找到Java运行环境，请安装JDK 17+"
    exit 1
fi

JAVA_VERSION=$(java -version 2>&1 | head -n 1 | cut -d '"' -f 2 | cut -d '.' -f 1)
if [ "$JAVA_VERSION" -lt 17 ]; then
    echo "⚠️  警告：Java版本为 $JAVA_VERSION，建议使用JDK 17+"
fi

# 检查Maven
if ! command -v mvn &> /dev/null; then
    echo "❌ 错误：未找到Maven，请安装Maven 3.6+"
    exit 1
fi

cd "$(dirname "$0")/../backend" || exit 1

echo ""
echo "📦 正在编译后端项目..."
mvn clean package -DskipTests

if [ $? -ne 0 ]; then
    echo "❌ 编译失败！"
    exit 1
fi

echo ""
echo "🚀 正在启动后端服务..."
echo "   服务地址：http://localhost:8080"
echo "   API文档：http://localhost:8080/swagger-ui.html（如果配置）"
echo ""
echo "   按 Ctrl+C 停止服务"
echo "========================================"

java -jar target/backend-0.0.1-SNAPSHOT.jar