-- =========================================
-- 完整重置和验证脚本
-- 使用这个脚本可以确保数据库是干净的
-- =========================================

-- 1. 删除并重新创建数据库（最彻底的方式）
DROP DATABASE IF EXISTS todo_db;
CREATE DATABASE todo_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE todo_db;

-- 2. 重新创建表结构
CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE todos (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description VARCHAR(500),
    completed BOOLEAN DEFAULT FALSE,
    user_id BIGINT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id(user_id),
    INDEX idx_user_completed(user_id, completed)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. 重要：这里不插入用户数据！让后端自动初始化
-- 后端启动时会自动创建测试用户，密码使用正确的BCrypt格式

-- 4. 验证表结构
SHOW TABLES;
DESCRIBE users;
DESCRIBE todos;

SELECT '数据库重置完成！' AS status;
SELECT '请启动后端服务，后端会自动创建测试用户' AS note;
SELECT '启动后使用: test / 123456 登录' AS login_info;
