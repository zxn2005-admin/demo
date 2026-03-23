package com.todo.backend.service;

import com.todo.backend.dto.TodoRequest;
import com.todo.backend.entity.Todo;
import com.todo.backend.repository.TodoRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

@Service
public class TodoService {
    @Autowired
    private TodoRepository todoRepository;

    public Map<String, Object> createTodo(TodoRequest request, Long userId) {
        Map<String, Object> response = new HashMap<>();

        Todo todo = new Todo();
        todo.setTitle(request.getTitle());
        todo.setDescription(request.getDescription());
        todo.setCompleted(request.getCompleted() != null ? request.getCompleted() : false);
        todo.setUserId(userId);

        todoRepository.save(todo);

        response.put("success", true);
        response.put("message", "创建成功");
        response.put("data", todo);
        return response;
    }

    public Map<String, Object> getTodoList(Long userId, Integer page, Integer size, Boolean completed) {
        Map<String, Object> response = new HashMap<>();

        Pageable pageable = PageRequest.of(page - 1, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        Page<Todo> todoPage;

        if (completed != null) {
            todoPage = todoRepository.findByUserIdAndCompleted(userId, completed, pageable);
        } else {
            todoPage = todoRepository.findByUserId(userId, pageable);
        }

        response.put("success", true);
        response.put("data", todoPage.getContent());
        response.put("total", todoPage.getTotalElements());
        response.put("totalPages", todoPage.getTotalPages());
        response.put("currentPage", page);
        return response;
    }

    public Map<String, Object> getTodoById(Long id, Long userId) {
        Map<String, Object> response = new HashMap<>();

        Optional<Todo> todoOptional = todoRepository.findByIdAndUserId(id, userId);
        if (todoOptional.isEmpty()) {
            response.put("success", false);
            response.put("message", "待办事项不存在");
            return response;
        }

        response.put("success", true);
        response.put("data", todoOptional.get());
        return response;
    }

    public Map<String, Object> updateTodo(Long id, TodoRequest request, Long userId) {
        Map<String, Object> response = new HashMap<>();

        Optional<Todo> todoOptional = todoRepository.findByIdAndUserId(id, userId);
        if (todoOptional.isEmpty()) {
            response.put("success", false);
            response.put("message", "待办事项不存在");
            return response;
        }

        Todo todo = todoOptional.get();
        if (request.getTitle() != null) {
            todo.setTitle(request.getTitle());
        }
        if (request.getDescription() != null) {
            todo.setDescription(request.getDescription());
        }
        if (request.getCompleted() != null) {
            todo.setCompleted(request.getCompleted());
        }

        todoRepository.save(todo);

        response.put("success", true);
        response.put("message", "更新成功");
        response.put("data", todo);
        return response;
    }

    public Map<String, Object> deleteTodo(Long id, Long userId) {
        Map<String, Object> response = new HashMap<>();

        Optional<Todo> todoOptional = todoRepository.findByIdAndUserId(id, userId);
        if (todoOptional.isEmpty()) {
            response.put("success", false);
            response.put("message", "待办事项不存在");
            return response;
        }

        todoRepository.delete(todoOptional.get());

        response.put("success", true);
        response.put("message", "删除成功");
        return response;
    }
}