package com.todo.backend.controller;

import com.todo.backend.dto.TodoRequest;
import com.todo.backend.service.TodoService;
import com.todo.backend.utils.SecurityUtils;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/todos")
public class TodoController {
    @Autowired
    private TodoService todoService;

    @Autowired
    private SecurityUtils securityUtils;

    @PostMapping
    public ResponseEntity<Map<String, Object>> createTodo(@Valid @RequestBody TodoRequest request) {
        Long userId = securityUtils.getCurrentUserId();
        if (userId == null) {
            return ResponseEntity.badRequest().body(Map.of("success", false, "message", "用户未登录"));
        }
        Map<String, Object> response = todoService.createTodo(request, userId);
        return ResponseEntity.ok(response);
    }

    @GetMapping
    public ResponseEntity<Map<String, Object>> getTodoList(
            @RequestParam(defaultValue = "1") Integer page,
            @RequestParam(defaultValue = "10") Integer size,
            @RequestParam(required = false) Boolean completed) {
        Long userId = securityUtils.getCurrentUserId();
        if (userId == null) {
            return ResponseEntity.badRequest().body(Map.of("success", false, "message", "用户未登录"));
        }
        Map<String, Object> response = todoService.getTodoList(userId, page, size, completed);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/{id}")
    public ResponseEntity<Map<String, Object>> getTodoById(@PathVariable Long id) {
        Long userId = securityUtils.getCurrentUserId();
        if (userId == null) {
            return ResponseEntity.badRequest().body(Map.of("success", false, "message", "用户未登录"));
        }
        Map<String, Object> response = todoService.getTodoById(id, userId);
        return ResponseEntity.ok(response);
    }

    @PutMapping("/{id}")
    public ResponseEntity<Map<String, Object>> updateTodo(
            @PathVariable Long id,
            @Valid @RequestBody TodoRequest request) {
        Long userId = securityUtils.getCurrentUserId();
        if (userId == null) {
            return ResponseEntity.badRequest().body(Map.of("success", false, "message", "用户未登录"));
        }
        Map<String, Object> response = todoService.updateTodo(id, request, userId);
        return ResponseEntity.ok(response);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, Object>> deleteTodo(@PathVariable Long id) {
        Long userId = securityUtils.getCurrentUserId();
        if (userId == null) {
            return ResponseEntity.badRequest().body(Map.of("success", false, "message", "用户未登录"));
        }
        Map<String, Object> response = todoService.deleteTodo(id, userId);
        return ResponseEntity.ok(response);
    }
}