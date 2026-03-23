import { defineStore } from 'pinia'

export const useUserStore = defineStore('user', {
  state: () => ({
    user: null,
    token: null
  }),

  getters: {
    isLoggedIn: (state) => !!state.token,
    getUsername: (state) => state.user?.username || ''
  },

  actions: {
    setUser(userData) {
      this.user = {
        id: userData.id,
        username: userData.username,
        email: userData.email
      }
      this.token = userData.token
      localStorage.setItem('token', userData.token)
      localStorage.setItem('user', JSON.stringify(this.user))
    },

    logout() {
      this.user = null
      this.token = null
      localStorage.removeItem('token')
      localStorage.removeItem('user')
    },

    restoreUser() {
      const token = localStorage.getItem('token')
      const user = localStorage.getItem('user')
      if (token && user) {
        this.token = token
        this.user = JSON.parse(user)
      }
    }
  }
})