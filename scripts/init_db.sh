#!/bin/bash
# 数据库初始化脚本

echo "========================================"
echo " 待办事项管理系统 - 数据库初始化脚本"
echo "========================================"

# 检查MySQL客户端
if ! command -v mysql &> /dev/null; then
    echo "❌ 错误：未找到MySQL客户端，请安装MySQL客户端或配置环境变量"
    exit 1
fi

read -p "请输入MySQL主机名 [localhost]: " DB_HOST
DB_HOST=${DB_HOST:-localhost}

read -p "请输入MySQL端口 [3306]: " DB_PORT
DB_PORT=${DB_PORT:-3306}

read -p "请输入MySQL用户名 [root]: " DB_USER
DB_USER=${DB_USER:-root}

read -s -p "请输入MySQL密码: " DB_PWD
echo ""

echo ""
echo "🔍 正在测试数据库连接..."
mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PWD" -e "SELECT VERSION();" 2>/dev/null

if [ $? -ne 0 ]; then
    echo "❌ 数据库连接失败，请检查连接参数！"
    exit 1
fi

echo "✅ 数据库连接成功！"
echo ""
echo "🗄️  正在初始化数据库和测试数据..."

SQL_FILE="$(dirname "$0")/../docs/db_init.sql"
if [ ! -f "$SQL_FILE" ]; then
    SQL_FILE="$(dirname "$0")/../backend/src/main/resources/schema.sql"
fi

mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PWD" < "$SQL_FILE" 2>&1 | grep -v "Using a password"

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ 数据库初始化成功！"
    echo ""
    echo "📋 测试账号信息："
    echo "   +-------------------------+"
    echo "   | 用户名 | 密码 | 邮箱      |"
    echo "   +-------------------------+"
    echo "   | test   | 123456 | test@example.com |"
    echo "   | admin  | 123456 | admin@example.com |"
    echo "   | demo   | 123456 | demo@example.com |"
    echo "   +-------------------------+"
    echo ""
    echo "🎉 可以启动应用了！"
else
    echo "❌ 数据库初始化失败！"
    exit 1
fi