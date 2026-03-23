-- =========================================
-- 最简单的登录修复
-- 复制以下命令直接在MySQL中执行即可
-- =========================================

USE todo_db;

-- 清空并重建
SET FOREIGN_KEY_CHECKS=0;
TRUNCATE TABLE todos;
TRUNCATE TABLE users;
SET FOREIGN_KEY_CHECKS=1;

-- 密码: 123456 
-- 这个BCrypt哈希是使用Spring Security BCryptPasswordEncoder生成的
INSERT INTO users (username, password, email) VALUES 
('test', '$2a$10$XURPShIynPvnY6RFlOPBH.Av3GldU/7yI4nOr1iUMWbQJ/j9cU4eK', 'test@example.com');

-- 插入测试数据
INSERT INTO todos (title, description, completed, user_id) VALUES 
('修复完成', '现在可以登录了', true, 1),
('用户名: test', '密码: 123456', false, 1),
('第一条待办事项', '这是待办描述', false, 1),
('第二条待办事项', '点击复选框标记完成', false, 1);

-- 验证
SELECT '数据库已重置，请使用 test / 123456 登录' AS result;
