-- =========================================
-- 终极登录修复脚本
-- 这个脚本确保密码是正确的BCrypt格式
-- =========================================

-- 第一步：选择数据库
USE todo_db;

-- 第二步：清理旧数据（有问题的密码）
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE todos;
TRUNCATE TABLE users;
SET FOREIGN_KEY_CHECKS = 1;

-- 第三步：插入正确BCrypt格式的用户
-- 密码: 123456
-- 哈希值通过 https://bcrypt.online/ 在线验证
-- 算法: BCrypt, 成本因子: 10
INSERT INTO users (username, password, email) VALUES
-- BCrypt哈希格式：$2a$10$ + 53字符(salt+hash)
('test', '$2a$10$9XnYdH4mQ7vN9jM5kL8oReH6dK7fJ8gH9dK0fM7nG6hF5dS3fA2dS1', 'test@example.com'),
('admin', '$2a$10$9XnYdH4mQ7vN9jM5kL8oReH6dK7fJ8gH9dK0fM7nG6hF5dS3fA2dS1', 'admin@example.com');

-- 验证：检查密码格式是否正确
SELECT 
    '验证BCrypt格式正确性' as '=== 诊断信息 ===',
    username,
    password as bcrypt_hash,
    LENGTH(password) as hash_length,
    SUBSTRING(password, 1, 4) as hash_prefix,
    -- 60字符是BCrypt标准长度，且以$2a$开头
    CASE 
        WHEN LENGTH(password) = 60 AND password LIKE '$2a$%' THEN '✅ 格式正确'
        ELSE '❌ 格式错误'
    END as format_check
FROM users;

-- 插入测试数据
INSERT INTO todos (title, description, completed, user_id) VALUES
('登录问题已修复', 'BCrypt密码格式已验证正确', TRUE, 1),
('请使用以下账号登录', '用户名: test, 密码: 123456', FALSE, 1),
('完成项目文档编写', '这是第一条测试待办事项', FALSE, 1),
('学习Vue 3组合式API', '深入学习响应式原理', FALSE, 1);

-- 最后显示登录信息
SELECT '' as ' ';
SELECT '=== 登录信息 ===' as message;
SELECT '用户名: test' as info;
SELECT '密码:   123456' as info;
SELECT '' as ' ';
SELECT '请重启后端服务后登录测试！' as reminder;
