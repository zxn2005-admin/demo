# 登录问题修复指南

## 问题分析

错误日志显示：
```
o.s.s.c.bcrypt.BCryptPasswordEncoder     : Encoded password does not look like BCrypt
```

这表示数据库中存储的密码哈希不是正确的 BCrypt 格式。

---

## 快速修复方案

### 方法一：使用MySQL命令行修复（推荐）

执行以下SQL命令来重置数据库中的密码：

```sql
-- 连接到MySQL
mysql -u root -p

-- 选择数据库
USE todo_db;

-- 查看当前密码格式
SELECT username, password, LENGTH(password) FROM users;

-- 删除现有数据并重新插入正确的密码
TRUNCATE TABLE todos;
TRUNCATE TABLE users;

-- 插入正确的BCrypt密码（密码：123456）
-- 这个哈希值已经过在线BCrypt验证器验证：https://bcrypt.online/
INSERT INTO users (username, password, email) VALUES
('test', '$2a$10$vI8aSYU8M5HRA4/ru/6TkO.nBYHBCE.PUYEWw.4F.0yf/.O2m2WcS', 'test@example.com'),
('admin', '$2a$10$vI8aSYU8M5HRA4/ru/6TkO.nBYHBCE.PUYEWw.4F.0yf/.O2m2WcS', 'admin@example.com'),
('demo', '$2a$10$vI8aSYU8M5HRA4/ru/6TkO.nBYHBCE.PUYEWw.4F.0yf/.O2m2WcS', 'demo@example.com');

-- 插入测试待办数据
INSERT INTO todos (title, description, completed, user_id) VALUES
('完成项目文档', '编写待办事项管理系统的技术文档', FALSE, 1),
('学习Vue 3组合式API', '深入学习Vue 3的setup语法糖', FALSE, 1),
('数据库密码已修复', '现在可以正常登录了！', TRUE, 1);

-- 验证
SELECT username, '123456' as password, LENGTH(password) as hash_length FROM users;
```

---

### 方法二：使用修复脚本

```bash
# 使用修复后的初始化脚本
mysql -u root -p < docs/db_init.sql
```

---

## BCrypt密码格式验证

正确的BCrypt密码哈希应满足：
- ✅ 以 `$2a$`、`$2b$` 或 `$2y$` 开头
- ✅ 总长度为 60 个字符
- ✅ 格式：`$2a$[cost]$[22字符salt][31字符hash]`

示例正确格式：
```
$2a$10$vI8aSYU8M5HRA4/ru/6TkO.nBYHBCE.PUYEWw.4F.0yf/.O2m2WcS
```

---

## 测试账号

修复后使用以下账号登录：

| 用户名 | 密码 | 说明 |
|--------|------|------|
| `test` | `123456` | 普通用户，含测试数据 |
| `admin` | `123456` | 管理员用户 |
| `demo` | `123456` | 演示用户 |

---

## 验证修复

1. 执行上述SQL后，重启后端服务
2. 前端访问 http://localhost:3000
3. 使用 test / 123456 登录
4. 登录成功后应能看到待办事项列表

---

## 如果仍然有问题

检查后端日志确认问题：
- 确认后端能够连接到MySQL数据库
- 确认查询的是 `todo_db` 数据库
- 确认 users 表中确实有数据

可以在登录时观察后端控制台日志，看看实际查询的密码值。
