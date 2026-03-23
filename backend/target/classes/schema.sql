-- =====================================================
-- 待办事项管理系统 - 数据库初始化脚本
-- =====================================================

-- 创建数据库（如果不存在）
CREATE DATABASE IF NOT EXISTS todo_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE todo_db;

-- -----------------------------------------------------
-- 用户表 users
-- -----------------------------------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    `username` VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
    `password` VARCHAR(100) NOT NULL COMMENT '加密密码',
    `email` VARCHAR(100) NOT NULL UNIQUE COMMENT '邮箱',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_username` (`username`),
    UNIQUE KEY `uk_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- -----------------------------------------------------
-- 待办事项表 todos
-- -----------------------------------------------------
DROP TABLE IF EXISTS `todos`;
CREATE TABLE `todos` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '待办ID',
    `title` VARCHAR(200) NOT NULL COMMENT '待办标题',
    `description` VARCHAR(500) COMMENT '待办描述',
    `completed` BOOLEAN NOT NULL DEFAULT FALSE COMMENT '完成状态',
    `user_id` BIGINT NOT NULL COMMENT '所属用户ID',
    `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_user_completed` (`user_id`, `completed`),
    CONSTRAINT `fk_todo_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='待办事项表';

-- -----------------------------------------------------
-- 插入测试用户数据
-- 密码都是：123456
-- -----------------------------------------------------
INSERT INTO `users` (`username`, `password`, `email`, `created_at`) VALUES
('test', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iFarm9We', 'test@example.com', NOW()),
('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iFarm9We', 'admin@example.com', NOW()),
('demo', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iFarm9We', 'demo@example.com', NOW());

-- -----------------------------------------------------
-- 插入测试待办数据（用户ID=1，test用户）
-- -----------------------------------------------------
INSERT INTO `todos` (`title`, `description`, `completed`, `user_id`, `created_at`) VALUES
('完成项目文档', '编写待办事项管理系统的技术文档', FALSE, 1, NOW() - INTERVAL 2 HOUR),
('学习Vue 3组合式API', '深入学习Vue 3的setup语法糖和响应式原理', FALSE, 1, NOW() - INTERVAL 1 HOUR),
('阅读Spring Security文档', '了解JWT认证的实现机制', TRUE, 1, NOW() - INTERVAL 1 DAY),
('代码Review', '检查团队成员提交的代码质量', FALSE, 1, NOW()),
('更新依赖版本', '检查并更新项目的Maven依赖到最新稳定版', FALSE, 1, NOW() - INTERVAL 30 MINUTE),
('备份数据库', '每周一次的生产数据库备份任务', TRUE, 1, NOW() - INTERVAL 2 DAY),
('部署测试环境', '将新版本部署到测试服务器进行验证', FALSE, 1, NOW() - INTERVAL 15 MINUTE),
('性能优化', '分析系统慢查询并进行优化', FALSE, 1, NOW() - INTERVAL 4 HOUR),
('编写单元测试', '为Service层编写单元测试用例', TRUE, 1, NOW() - INTERVAL 6 HOUR),
('接口联调', '与前端团队进行API接口联调', FALSE, 1, NOW() - INTERVAL 45 MINUTE),
('整理会议纪要', '整理本周项目例会的讨论内容', FALSE, 1, NOW() - INTERVAL 3 HOUR),
('修复Bug #1234', '修复登录超时的Bug', TRUE, 1, NOW() - INTERVAL 5 HOUR),
('技术分享准备', '准备下周的技术分享PPT', FALSE, 1, NOW() - INTERVAL 8 HOUR),
('服务器监控', '检查服务器的CPU、内存、磁盘使用情况', FALSE, 1, NOW() - INTERVAL 20 MINUTE),
('需求评审', '参与新功能的需求评审会议', TRUE, 1, NOW() - INTERVAL 12 HOUR);

-- -----------------------------------------------------
-- 插入测试待办数据（用户ID=2，admin用户）
-- -----------------------------------------------------
INSERT INTO `todos` (`title`, `description`, `completed`, `user_id`, `created_at`) VALUES
('系统架构设计评审', '评审新模块的架构设计方案', FALSE, 2, NOW() - INTERVAL 1 HOUR),
('团队周会', '组织团队进行每周进度同步', FALSE, 2, NOW()),
('客户需求沟通', '与关键客户进行需求沟通', FALSE, 2, NOW() - INTERVAL 30 MINUTE),
('技术债务清理', '清理代码中的技术债务', TRUE, 2, NOW() - INTERVAL 2 DAY);

-- -----------------------------------------------------
-- 显示初始化结果
-- -----------------------------------------------------
SELECT 
    'users' AS table_name, 
    COUNT(*) AS record_count 
FROM users
UNION ALL
SELECT 
    'todos' AS table_name, 
    COUNT(*) AS record_count 
FROM todos;

SELECT 
    u.username,
    u.email,
    COUNT(t.id) AS todo_count,
    SUM(CASE WHEN t.completed THEN 1 ELSE 0 END) AS completed_count,
    SUM(CASE WHEN NOT t.completed THEN 1 ELSE 0 END) AS pending_count
FROM users u
LEFT JOIN todos t ON u.id = t.user_id
GROUP BY u.id, u.username, u.email;