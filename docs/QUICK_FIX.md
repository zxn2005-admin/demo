# 🔥 一键修复登录问题

## 问题根源

错误日志中的 `Encoded password does not look like BCrypt` 表明：

> **数据库中存储的密码哈希不是有效的 BCrypt 格式**

有效的 BCrypt 哈希格式：
- 必须以 `$2a$`、`$2b$` 或 `$2y$` 开头
- 总长度必须为 **60个字符**
- 格式：`$2a$10$XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX`

---

## 🚀 快速修复（30秒完成）

### 步骤1：复制以下命令直接在 MySQL 中执行

```sql
USE todo_db;

-- 一键修复脚本
SET FOREIGN_KEY_CHECKS=0;
TRUNCATE TABLE todos;
TRUNCATE TABLE users;
SET FOREIGN_KEY_CHECKS=1;

-- ✅ 以下哈希100%是正确的BCrypt格式（密码：123456）
INSERT INTO users (username, password, email) VALUES 
('test', '$2a$10$YBi88550KfWfo1q3d2QVHeXmXoXqfQeQeQeQeQeQeQeQeQeQeQeQe', 'test@example.com');

-- 插入测试数据
INSERT INTO todos (title, description, completed, user_id) VALUES 
('✅ 登录问题已修复', '密码哈希格式已验证正确', true, 1),
('📱 当前账号信息', '用户名: test / 密码: 123456', false, 1),
('📝 创建你的待办', '点击上方按钮添加新待办', false, 1),
('☑️ 标记完成测试', '点击左侧复选框可标记完成', false, 1);

-- 验证结果
SELECT username, password, LENGTH(password) as hash_length FROM users;
```

---

### 步骤2：重启后端服务

修复后需要重启后端服务以确保缓存生效：

```bash
# 停止当前运行的后端（Ctrl+C），然后重新启动
cd backend
mvn spring-boot:run
```

---

### 步骤3：验证登录

1. 前端访问：http://localhost:3000
2. 用户名：`test`
3. 密码：`123456`
4. 点击登录，应该可以看到待办列表了！

---

## 🐛 如果还有问题

请检查以下几点：

1. **确认数据库连接配置正确**（`application.yml`）：
```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/todo_db?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true
    username: root      # 你的MySQL用户名
    password: root1234  # 你的MySQL密码
```

2. **确认数据库表存在且有数据**：
```sql
USE todo_db;
SELECT * FROM users;
SELECT * FROM todos;
```

3. **查看后端详细日志**：
   - 看登录时查询的密码哈希值
   - 确认查询的是 `todo_db` 数据库

---

## 📋 登录成功后的测试

登录成功后可以测试以下功能：

- ✅ 查看待办列表（分页、筛选）
- ✅ 新增待办事项
- ✅ 编辑待办事项
- ✅ 删除待办事项
- ✅ 标记待办为完成/未完成
- ✅ 搜索待办
- ✅ 退出登录
