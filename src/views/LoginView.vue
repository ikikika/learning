<script setup lang="ts">
import { ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()
const router = useRouter()
const route = useRoute()
const email = ref('alex@taskflow.dev')
const password = ref('demo')
const error = ref('')
const loading = ref(false)

async function submit() {
  error.value = ''
  loading.value = true
  try {
    await auth.login(email.value, password.value)
    router.push(typeof route.query.redirect === 'string' ? route.query.redirect : '/dashboard')
  } catch (reason) {
    error.value = reason instanceof Error ? reason.message : 'Unable to sign in'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="auth-page">
    <v-card class="auth-card" elevation="12">
      <div class="auth-brand"><v-icon size="32" color="primary">mdi-checkbox-marked-circle-outline</v-icon><strong>TaskFlow</strong></div>
      <h1>Welcome back</h1>
      <p class="muted mb-6">Sign in to continue to your workspace</p>
      <v-alert v-if="error" type="error" density="compact" class="mb-4">{{ error }}</v-alert>
      <v-form @submit.prevent="submit">
        <v-text-field v-model="email" label="Email" type="email" prepend-inner-icon="mdi-email-outline" variant="outlined" />
        <v-text-field v-model="password" label="Password" type="password" prepend-inner-icon="mdi-lock-outline" variant="outlined" />
        <v-btn type="submit" block size="large" color="primary" :loading="loading">Sign in</v-btn>
      </v-form>
      <p class="auth-switch">New to TaskFlow? <RouterLink to="/register">Create an account</RouterLink></p>
      <p class="mock-note">Development mock authentication — demo credentials are prefilled.</p>
    </v-card>
  </div>
</template>
