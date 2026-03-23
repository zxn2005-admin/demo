package com.todo.backend.utils;

import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

public class PasswordGenerator {
    public static void main(String[] args) {
        BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();
        String rawPassword = "123456";
        String encodedPassword = encoder.encode(rawPassword);
        
        System.out.println("原始密码: " + rawPassword);
        System.out.println("BCrypt哈希: " + encodedPassword);
        System.out.println("哈希长度: " + encodedPassword.length());
        System.out.println("是否以$2a$开头: " + encodedPassword.startsWith("$2a$"));
        
        // 验证密码匹配
        boolean matches = encoder.matches(rawPassword, encodedPassword);
        System.out.println("密码匹配验证: " + matches);
        
        // 再生成几个，确认格式
        System.out.println("\n再生成几个验证格式一致性:");
        for (int i = 0; i < 3; i++) {
            System.out.println(encoder.encode(rawPassword));
        }
    }
}
