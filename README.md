# 待办事项管理系统

一个基于 Vue 3 + Spring Boot 的全栈待办事项管理应用，支持用户注册登录、待办事项的 CRUD 操作。

## 技术栈

### 前端
- Vue 3 + Vite
- Element Plus UI 组件库
- Vue Router 4 路由管理
- Pinia 状态管理
- Axios HTTP 客户端

### 后端
- Spring Boot 3.2
- Spring Security + JWT 认证
- Spring Data JPA
- MySQL 数据库
- Maven 项目管理

## 项目结构

```
domo/
├── backend/           # 后端 Spring Boot 项目
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/todo/backend/
│   │   │   │   ├── config/          # 配置类
│   │   │   │   ├── controller/      # 控制层
│   │   │   │   ├── dto/             # 数据传输对象
│   │   │   │   ├── entity/          # 实体类
│   │   │   │   ├── repository/      # 数据访问层
│   │   │   │   ├── security/        # 安全认证
│   │   │   │   ├── service/         # 业务逻辑层
│   │   │   │   ├── utils/           # 工具类
│   │   │   │   └── BackendApplication.java
│   │   │   └── resources/
│   │   │       └── application.yml  # 应用配置
│   │   └── test/
│   └── pom.xml
└── frontend/         # 前端 Vue 项目
    ├── src/
    │   ├── assets/          # 静态资源
    │   ├── components/      # 公共组件
    │   ├── router/          # 路由配置
    │   ├── service/         # API 服务
    │   ├── store/           # 状态管理
    │   ├── views/           # 页面组件
    │   ├── App.vue
    │   ├── main.js
    │   └── style.css
    ├── index.html
    ├── package.json
    └── vite.config.js
```

## 快速开始

### 环境要求

- JDK 17+
- Node.js 16+
- MySQL 8.0+
- Maven 3.6+

### 数据库配置

1. 创建 MySQL 数据库：
```sql
CREATE DATABASE todo_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

2. 修改后端配置文件 `backend/src/main/resources/application.yml`：
```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/todo_db?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai&useSSL=false&allowPublicKeyRetrieval=true
    username: root  # 你的 MySQL 用户名
    password: 123456  # 你的 MySQL 密码
```

### 启动后端服务

```bash
cd backend

# 安装依赖并启动
mvn clean install
mvn spring-boot:run

# 或直接运行 jar
java -jar target/backend-0.0.1-SNAPSHOT.jar
```

后端服务将在 `http://localhost:8080` 启动。

### 启动前端服务

```bash
cd frontend

# 安装依赖
npm install

# 启动开发服务器
npm run dev

# 构建生产版本
npm run build
```

前端服务将在 `http://localhost:3000` 启动。

## API 接口文档

### 用户认证接口

#### 1. 用户注册
- **POST** `/api/auth/register`
- **请求参数**：
```json
{
  "username": "用户名 (3-50字符)",
  "password": "密码 (6-100字符)",
  "email": "邮箱地址"
}
```
- **响应示例**：
```json
{
  "success": true,
  "message": "注册成功"
}
```

#### 2. 用户登录
- **POST** `/api/auth/login`
- **请求参数**：
```json
{
  "username": "用户名",
  "password": "密码"
}
```
- **响应示例**：
```json
{
  "success": true,
  "token": "JWT 令牌",
  "id": 用户ID,
  "username": "用户名",
  "email": "邮箱",
  "message": "登录成功"
}
```

### 待办事项接口

所有接口需要在请求头中携带 `Authorization: Bearer {token}`

#### 1. 获取待办列表
- **GET** `/api/todos`
- **查询参数**：
  - `page`: 页码（默认: 1）
  - `size`: 每页数量（默认: 10）
  - `completed`: 完成状态筛选（可选: true/false）
- **响应示例**：
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "title": "待办标题",
      "description": "待办描述",
      "completed": false,
      "userId": 1,
      "createdAt": "2024-01-01T12:00:00",
      "updatedAt": "2024-01-01T12:00:00"
    }
  ],
  "total": 10,
  "totalPages": 1,
  "currentPage": 1
}
```

#### 2. 创建待办
- **POST** `/api/todos`
- **请求参数**：
```json
{
  "title": "待办标题 (必填)",
  "description": "待办描述 (可选)",
  "completed": false  // 可选，默认 false
}
```

#### 3. 获取单个待办详情
- **GET** `/api/todos/{id}`

#### 4. 更新待办
- **PUT** `/api/todos/{id}`
- **请求参数**同创建接口（支持部分字段更新）

#### 5. 删除待办
- **DELETE** `/api/todos/{id}`

## 功能特性

### 用户模块
- [x] 用户注册（用户名、邮箱、密码）
- [x] 用户登录（JWT 令牌）
- [x] 密码加密存储（BCrypt）
- [x] 登录状态保持（本地存储）
- [x] 退出登录

### 待办模块
- [x] 新增待办事项
- [x] 查看待办列表（分页）
- [x] 编辑待办事项
- [x] 删除待办事项
- [x] 标记待办完成/待完成
- [x] 按状态筛选（全部/待完成/已完成）
- [x] 搜索待办事项
- [x] 响应式布局（支持 PC/移动端）

### 安全特性
- [x] JWT 无状态认证
- [x] 接口权限控制（仅登录用户可操作）
- [x] 数据隔离（用户只能看到自己的待办）
- [x] CORS 跨域支持
- [x] Token 过期自动跳转登录

## 数据库表结构

### users 用户表
| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | BIGINT | 主键ID |
| username | VARCHAR(50) | 用户名（唯一） |
| password | VARCHAR(100) | 加密密码 |
| email | VARCHAR(100) | 邮箱（唯一） |
| created_at | DATETIME | 创建时间 |
| updated_at | DATETIME | 更新时间 |

### todos 待办表
| 字段名 | 类型 | 说明 |
|--------|------|------|
| id | BIGINT | 主键ID |
| title | VARCHAR(200) | 待办标题 |
| description | VARCHAR(500) | 待办描述 |
| completed | BOOLEAN | 完成状态 |
| user_id | BIGINT | 所属用户ID |
| created_at | DATETIME | 创建时间 |
| updated_at | DATETIME | 更新时间 |

## 开发说明

### 前端开发
- 组件式开发，模块化管理
- Pinia 管理全局状态
- Axios 统一封装 API 请求
- Element Plus 提供 UI 组件
- CSS 响应式设计

### 后端开发
- 分层架构（Controller/Service/Repository/DTO）
- RESTful API 设计规范
- Spring Security + JWT 安全认证
- 全局异常处理
- 数据校验和参数绑定

## 许可证

MIT