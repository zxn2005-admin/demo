package com.todo.backend.config;

import com.todo.backend.entity.Todo;
import com.todo.backend.entity.User;
import com.todo.backend.repository.TodoRepository;
import com.todo.backend.repository.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.security.crypto.password.PasswordEncoder;

/**
 * 开发环境下自动初始化测试数据
 * 确保密码使用正确的BCrypt格式
 */
@Configuration
@Profile("!production")
public class DatabaseInitializer {

    private static final Logger logger = LoggerFactory.getLogger(DatabaseInitializer.class);
    private static final String TEST_PASSWORD = "123456";

    @Bean
    public CommandLineRunner initDatabase(UserRepository userRepository,
                                          TodoRepository todoRepository,
                                          PasswordEncoder passwordEncoder) {
        return args -> {
            logger.info("=== 正在检查/初始化测试数据 ===");

            // 如果test用户不存在，则创建
            if (!userRepository.existsByUsername("test")) {
                logger.info("创建测试用户: test / 123456");

                String encodedPassword = passwordEncoder.encode(TEST_PASSWORD);
                logger.info("生成的BCrypt密码哈希: {}", encodedPassword);
                logger.info("哈希长度: {}", encodedPassword.length());
                logger.info("是否以$2a$开头: {}", encodedPassword.startsWith("$2a$"));

                // 验证密码哈希
                boolean matches = passwordEncoder.matches(TEST_PASSWORD, encodedPassword);
                logger.info("密码哈希验证: {}", matches ? "通过" : "失败");

                User user = new User();
                user.setUsername("test");
                user.setEmail("test@example.com");
                user.setPassword(encodedPassword);
                userRepository.save(user);

                // 为测试用户创建待办事项
                createTodosForUser(todoRepository, user.getId());

                logger.info("=== 测试数据初始化完成 ===");
                logger.info("测试账号: test / {}", TEST_PASSWORD);
            } else {
                logger.info("测试用户已存在，跳过初始化");
                logger.info("=== 可使用账号登录: test / {} ===", TEST_PASSWORD);
            }

            // 显示当前数据库中的用户信息（用于调试）
            logger.info("=== 当前系统用户列表 ===");
            userRepository.findAll().forEach(u -> {
                logger.info("用户: {}, 邮箱: {}", u.getUsername(), u.getEmail());
            });
        };
    }

    private void createTodosForUser(TodoRepository todoRepository, Long userId) {
        String[][] todos = {
                {"完成项目文档编写", "编写待办事项管理系统的技术文档和API说明"},
                {"学习Vue 3组合式API", "深入学习Vue 3的setup语法糖和响应式原理"},
                {"代码Review会议", "周一下午3点进行团队代码Review"},
                {"更新依赖版本", "检查并更新项目的Maven依赖到最新稳定版"},
                {"数据库备份", "每周一次的生产数据库备份任务"},
                {"性能优化分析", "分析系统慢查询并进行优化"},
                {"接口联调测试", "与前端团队进行API接口联调"},
                {"部署测试环境", "将新版本部署到测试服务器"}
        };

        for (int i = 0; i < todos.length; i++) {
            Todo todo = new Todo();
            todo.setTitle(todos[i][0]);
            todo.setDescription(todos[i][1]);
            todo.setCompleted(i < 2); // 前两个设为已完成
            todo.setUserId(userId);
            todoRepository.save(todo);
        }

        logger.info("为测试用户创建了 {} 条待办事项", todos.length);
    }
}
