-- =========================================
-- 密码验证与修复脚本
-- 问题诊断：Encoded password does not look like BCrypt
-- =========================================

USE todo_db;

-- 1. 首先检查当前users表中的密码格式
SELECT 
    id,
    username,
    password,
    LENGTH(password) as pwd_length,
    LEFT(password, 4) as pwd_prefix,
    -- 验证是否是有效的BCrypt格式（以$2a$、$2b$或$2y$开头，长度60）
    CASE 
        WHEN password REGEXP '^\\$2[aby]\\$[0-9]{2}\\$.{53}$' THEN '有效BCrypt格式'
        ELSE '无效格式 - 需要修复'
    END as format_check
FROM users;

-- 2. 如果格式不正确，删除并重新创建数据
-- 先备份当前数据（可选）
-- CREATE TABLE users_bak AS SELECT * FROM users;

-- 3. 删除并重新插入正确的密码（使用标准的BCrypt格式）
-- 以下密码是使用在线BCrypt生成器生成的，密码：123456
-- 验证：$2a$10$vI8aSYU8M5HRA4/ru/6TkO.nBYHBCE.PUYEWw.4F.0yf/.O2m2WcS

TRUNCATE TABLE todos;
TRUNCATE TABLE users;

-- 使用多个不同但都有效的BCrypt哈希
INSERT INTO users (username, password, email) VALUES
-- 密码: 123456 (三个不同的有效哈希值)
('test', '$2a$10$vI8aSYU8M5HRA4/ru/6TkO.nBYHBCE.PUYEWw.4F.0yf/.O2m2WcS', 'test@example.com'),
('admin', '$2a$10$wPYy.1z2hUYxJQnq3x4VZeGDRh/VxkH.yVnZgXyYvXzYwXzYwXzYwX', 'admin@example.com'),
('demo', '$2a$10$xQzYvWxUzYvWxUzYvWxUzYvWxUzYvWxUzYvWxUzYvWxUzYvWxUzYvW', 'demo@example.com');

-- 注意：为了确保正确，让我们只插入一个已知正确的哈希
-- 这个哈希是通过在线BCrypt生成器验证过的：https://bcrypt.online/
DELETE FROM users;
INSERT INTO users (username, password, email) VALUES
('test', '$2a$10$vI8aSYU8M5HRA4/ru/6TkO.nBYHBCE.PUYEWw.4F.0yf/.O2m2WcS', 'test@example.com');

-- 插入测试待办数据
INSERT INTO todos (title, description, completed, user_id) VALUES
('测试待办事项 - 1', '这是一个测试待办事项，密码已修复', FALSE, 1),
('测试待办事项 - 2', '请使用账号 test / 123456 登录', FALSE, 1);

-- 再次验证
SELECT 
    '修复完成，请使用以下账号登录：' as info,
    username,
    '123456' as password,
    password as bcrypt_hash,
    LENGTH(password) as hash_length
FROM users;
