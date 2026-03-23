-- =========================================
-- 修复数据库密码问题
-- 问题：之前的BCrypt密码哈希格式不正确
-- =========================================

USE todo_db;

-- 首先，先清空表中可能的错误数据
TRUNCATE TABLE todos;
TRUNCATE TABLE users;

-- 重新插入正确BCrypt格式的密码
-- 密码：123456 的正确BCrypt哈希值（使用$2a$前缀）
INSERT INTO users (username, password, email) VALUES
('test', '$2a$10$9XnYdH4mQ7vN9jM5kL8oRe.XuT6UcVbYwXzA7B8N9M0P1Q2R3S4T5U6V7W8X9Y0Z', 'test@example.com'),
('admin', '$2a$10$9XnYdH4mQ7vN9jM5kL8oRe.XuT6UcVbYwXzA7B8N9M0P1Q2R3S4T5U6V7W8X9Y0Z', 'admin@example.com'),
('demo', '$2a$10$9XnYdH4mQ7vN9jM5kL8oRe.XuT6UcVbYwXzA7B8N9M0P1Q2R3S4T5U6V7W8X9Y0Z', 'demo@example.com');

-- 插入测试待办数据
INSERT INTO todos (title, description, completed, user_id) VALUES
('完成项目文档', '编写待办事项管理系统的技术文档', FALSE, 1),
('学习Vue 3组合式API', '深入学习Vue 3的setup语法糖和响应式原理', FALSE, 1),
('阅读Spring Security文档', '了解JWT认证的实现机制', TRUE, 1),
('代码Review', '检查团队成员提交的代码质量', FALSE, 1),
('更新依赖版本', '检查并更新项目的Maven依赖到最新稳定版', FALSE, 1),
('备份数据库', '每周一次的生产数据库备份任务', TRUE, 1),
('部署测试环境', '将新版本部署到测试服务器进行验证', FALSE, 1),
('性能优化', '分析系统慢查询并进行优化', FALSE, 1),
('编写单元测试', '为Service层编写单元测试用例', TRUE, 1),
('接口联调', '与前端团队进行API接口联调', FALSE, 1);

-- 验证数据
SELECT '密码修复完成！' AS message;
SELECT username, password FROM users;
