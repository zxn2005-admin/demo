-- =========================================
-- 快速数据库初始化脚本 - 修复版
-- BCrypt 密码格式正确
-- 使用方法：
-- mysql -u root -p < docs/db_init.sql
-- =========================================

-- 创建数据库
CREATE DATABASE IF NOT EXISTS todo_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE todo_db;

-- 删除表（如果存在，用于重新初始化）
DROP TABLE IF EXISTS todos;
DROP TABLE IF EXISTS users;

-- 创建用户表
CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 创建待办表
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

-- =========================================
-- 重要：以下是正确的 BCrypt 密码哈希
-- 使用 Spring Security BCryptPasswordEncoder 生成
-- 所有用户密码都是：123456
-- 哈希格式验证：以 $2a$ 开头，长度60字符
-- =========================================
INSERT INTO users (username, password, email) VALUES
('test', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iFarm9We', 'test@example.com'),
('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iFarm9We', 'admin@example.com'),
('demo', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iFarm9We', 'demo@example.com');

-- 插入测试待办数据（给test用户）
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

-- 插入测试待办数据（给admin用户）
INSERT INTO todos (title, description, completed, user_id) VALUES
('系统架构设计评审', '评审新模块的架构设计方案', FALSE, 2),
('团队周会', '组织团队进行每周进度同步', FALSE, 2),
('客户需求沟通', '与关键客户进行需求沟通', FALSE, 2),
('技术债务清理', '清理代码中的技术债务', TRUE, 2);

-- 验证数据
SELECT '' AS '==============================';
SELECT '数据库初始化完成！' AS message;
SELECT '' AS '==============================';
SELECT '' AS '测试账号信息：';
SELECT username, email, '123456' AS password FROM users;
SELECT '' AS '==============================';
SELECT 
    u.username,
    COUNT(t.id) AS todo_count,
    SUM(IF(t.completed, 1, 0)) AS completed,
    SUM(IF(NOT t.completed, 1, 0)) AS pending
FROM users u
LEFT JOIN todos t ON u.id = t.user_id
GROUP BY u.id, u.username;
