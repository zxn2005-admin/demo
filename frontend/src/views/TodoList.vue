<template>
  <div class="container" style="padding-top: 40px; padding-bottom: 40px">
    <div class="card">
      <div class="header">
        <h1 style="font-size: 24px; color: #333; margin: 0">
          <el-icon style="margin-right: 8px; color: #409eff"><List /></el-icon>
          待办事项管理
        </h1>
        <div class="user-info">
          <el-avatar :size="32" style="background-color: #409eff">
            {{ userStore.getUsername.charAt(0).toUpperCase() }}
          </el-avatar>
          <span style="color: #666">{{ userStore.getUsername }}</span>
          <el-button type="danger" link @click="handleLogout">退出登录</el-button>
        </div>
      </div>

      <div class="todo-header">
        <div class="todo-actions">
          <el-button type="primary" @click="openDialog">
            <el-icon><Plus /></el-icon>
            新增待办
          </el-button>
          <el-input
            v-model="searchKeyword"
            placeholder="搜索待办事项..."
            style="width: 240px"
            clearable
            @input="handleSearch"
          >
            <template #prefix>
              <el-icon><Search /></el-icon>
            </template>
          </el-input>
        </div>
      </div>

      <div class="filter-tabs">
        <el-tabs v-model="activeTab" @tab-change="handleTabChange">
          <el-tab-pane label="全部" name="all" />
          <el-tab-pane label="待完成" name="pending" />
          <el-tab-pane label="已完成" name="completed" />
        </el-tabs>
      </div>

      <div v-if="loading" style="text-align: center; padding: 40px">
        <el-icon size="40" style="color: #409eff">
          <Loading />
        </el-icon>
      </div>

      <div v-else-if="todoList.length === 0" class="empty-state">
        <div class="empty-state-icon">📝</div>
        <p>暂无待办事项，点击上方按钮添加吧~</p>
      </div>

      <div v-else>
        <div
          v-for="todo in filteredTodoList"
          :key="todo.id"
          class="todo-item"
          :class="{ completed: todo.completed }"
        >
          <el-checkbox
            v-model="todo.completed"
            class="todo-checkbox"
            @change="toggleStatus(todo)"
          />
          <div class="todo-content">
            <div class="todo-title">{{ todo.title }}</div>
            <div v-if="todo.description" class="todo-description">
              {{ todo.description }}
            </div>
            <div class="todo-time">
              创建时间：{{ formatTime(todo.createdAt) }}
            </div>
          </div>
          <div class="todo-item-actions">
            <el-button
              type="primary"
              link
              size="small"
              @click="openDialog(todo)"
            >
              <el-icon><Edit /></el-icon>
            </el-button>
            <el-button
              type="danger"
              link
              size="small"
              @click="handleDelete(todo.id)"
            >
              <el-icon><Delete /></el-icon>
            </el-button>
          </div>
        </div>
      </div>

      <div class="pagination-container" v-if="total > 0">
        <el-pagination
          v-model:current-page="currentPage"
          v-model:page-size="pageSize"
          :total="total"
          :page-sizes="[5, 10, 20, 50]"
          layout="total, sizes, prev, pager, next, jumper"
          @size-change="handleSizeChange"
          @current-change="handleCurrentChange"
        />
      </div>
    </div>
  </div>

  <el-dialog
    v-model="dialogVisible"
    :title="isEdit ? '编辑待办' : '新增待办'"
    width="500px"
    :close-on-click-modal="false"
  >
    <el-form
      ref="todoFormRef"
      :model="todoForm"
      :rules="todoRules"
      label-position="top"
    >
      <el-form-item label="标题" prop="title">
        <el-input
          v-model="todoForm.title"
          placeholder="请输入待办事项标题"
          maxlength="200"
          show-word-limit
        />
      </el-form-item>
      <el-form-item label="描述" prop="description">
        <el-input
          v-model="todoForm.description"
          type="textarea"
          :rows="3"
          placeholder="请输入描述（可选）"
          maxlength="500"
          show-word-limit
        />
      </el-form-item>
      <el-form-item label="状态" prop="completed">
        <el-radio-group v-model="todoForm.completed">
          <el-radio :label="false">待完成</el-radio>
          <el-radio :label="true">已完成</el-radio>
        </el-radio-group>
      </el-form-item>
    </el-form>
    <template #footer>
      <span class="dialog-footer">
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" :loading="submitLoading" @click="handleSubmit">
          确定
        </el-button>
      </span>
    </template>
  </el-dialog>

  <el-dialog
    v-model="deleteDialogVisible"
    title="确认删除"
    width="400px"
  >
    <p>确定要删除这条待办事项吗？此操作不可恢复。</p>
    <template #footer>
      <span class="dialog-footer">
        <el-button @click="deleteDialogVisible = false">取消</el-button>
        <el-button type="danger" :loading="deleteLoading" @click="confirmDelete">
          删除
        </el-button>
      </span>
    </template>
  </el-dialog>
</template>

<script setup>
import { ref, reactive, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElForm, ElMessageBox } from 'element-plus'
import {
  List,
  Plus,
  Search,
  Edit,
  Delete,
  Loading
} from '@element-plus/icons-vue'
import { todoApi } from '../service/api'
import { useUserStore } from '../store/user'

const router = useRouter()
const userStore = useUserStore()

const loading = ref(false)
const submitLoading = ref(false)
const deleteLoading = ref(false)
const dialogVisible = ref(false)
const deleteDialogVisible = ref(false)
const todoFormRef = ref()
const isEdit = ref(false)
const editId = ref(null)
const searchKeyword = ref('')
const activeTab = ref('all')

const currentPage = ref(1)
const pageSize = ref(10)
const total = ref(0)
const todoList = ref([])

const todoForm = reactive({
  title: '',
  description: '',
  completed: false
})

const todoRules = {
  title: [
    { required: true, message: '请输入待办事项标题', trigger: 'blur' },
    { max: 200, message: '标题不能超过200个字符', trigger: 'blur' }
  ],
  description: [
    { max: 500, message: '描述不能超过500个字符', trigger: 'blur' }
  ]
}

const filteredTodoList = computed(() => {
  if (!searchKeyword.value) {
    return todoList.value
  }
  const keyword = searchKeyword.value.toLowerCase()
  return todoList.value.filter(
    todo =>
      todo.title.toLowerCase().includes(keyword) ||
      (todo.description && todo.description.toLowerCase().includes(keyword))
  )
})

const formatTime = (time) => {
  if (!time) return '-'
  const date = new Date(time)
  return date.toLocaleString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit'
  })
}

const fetchTodoList = async () => {
  loading.value = true
  try {
    let completed = null
    if (activeTab.value === 'pending') completed = false
    if (activeTab.value === 'completed') completed = true

    const res = await todoApi.getList({
      page: currentPage.value,
      size: pageSize.value,
      completed
    })

    if (res.success) {
      todoList.value = res.data
      total.value = res.total
    }
  } catch (error) {
    console.error('获取待办列表失败:', error)
  } finally {
    loading.value = false
  }
}

const handleTabChange = () => {
  currentPage.value = 1
  fetchTodoList()
}

const handleSearch = () => {
  // 前端过滤
}

const handleSizeChange = (val) => {
  pageSize.value = val
  currentPage.value = 1
  fetchTodoList()
}

const handleCurrentChange = (val) => {
  currentPage.value = val
  fetchTodoList()
}

const openDialog = (todo = null) => {
  isEdit.value = !!todo
  editId.value = todo?.id || null
  
  if (todo) {
    todoForm.title = todo.title
    todoForm.description = todo.description || ''
    todoForm.completed = todo.completed
  } else {
    todoForm.title = ''
    todoForm.description = ''
    todoForm.completed = false
  }
  
  dialogVisible.value = true
}

const handleSubmit = async () => {
  if (!todoFormRef.value) return
  
  try {
    await todoFormRef.value.validate()
    submitLoading.value = true

    let res
    if (isEdit.value) {
      res = await todoApi.update(editId.value, todoForm)
    } else {
      res = await todoApi.create(todoForm)
    }

    if (res.success) {
      ElMessage.success(isEdit.value ? '更新成功' : '创建成功')
      dialogVisible.value = false
      fetchTodoList()
    } else {
      ElMessage.error(res.message || '操作失败')
    }
  } catch (error) {
    console.error('提交失败:', error)
  } finally {
    submitLoading.value = false
  }
}

const toggleStatus = async (todo) => {
  try {
    const res = await todoApi.update(todo.id, { completed: todo.completed })
    if (res.success) {
      ElMessage.success(todo.completed ? '已标记为完成' : '已标记为待完成')
      fetchTodoList()
    }
  } catch (error) {
    console.error('更新状态失败:', error)
    todo.completed = !todo.completed
  }
}

const handleDelete = (id) => {
  editId.value = id
  deleteDialogVisible.value = true
}

const confirmDelete = async () => {
  try {
    deleteLoading.value = true
    const res = await todoApi.delete(editId.value)
    
    if (res.success) {
      ElMessage.success('删除成功')
      deleteDialogVisible.value = false
      fetchTodoList()
    } else {
      ElMessage.error(res.message || '删除失败')
    }
  } catch (error) {
    console.error('删除失败:', error)
  } finally {
    deleteLoading.value = false
  }
}

const handleLogout = () => {
  ElMessageBox.confirm('确定要退出登录吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    userStore.logout()
    router.push('/login')
    ElMessage.success('已退出登录')
  }).catch(() => {})
}

onMounted(() => {
  userStore.restoreUser()
  fetchTodoList()
})
</script>

<style scoped>
.el-tabs__nav-wrap::after {
  background-color: #eee;
}

.dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 12px;
}
</style>