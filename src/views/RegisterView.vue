<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()
const router = useRouter()
const name = ref('')
const email = ref('')
const password = ref('')
const error = ref('')

async function submit() {
  error.value = ''
  try {
    await auth.register(name.value, email.value, password.value)
    router.push('/dashboard')
  } catch (reason) {
    error.value = reason instanceof Error ? reason.message : 'Unable to register'
  }
}
</script>

<template>
  <div class="auth-page">
    <v-card class="auth-card" elevation="12">
      <div class="auth-brand"><v-icon size="32" color="primary">mdi-checkbox-marked-circle-outline</v-icon><strong>TaskFlow</strong></div>
      <h1>Create your account</h1>
      <p class="muted mb-6">Start organizing work with your team</p>
      <v-alert v-if="error" type="error" density="compact" class="mb-4">{{ error }}</v-alert>
      <v-form @submit.prevent="submit">
        <v-text-field v-model="name" label="Full name" variant="outlined" />
        <v-text-field v-model="email" label="Email" type="email" variant="outlined" />
        <v-text-field v-model="password" label="Password" type="password" variant="outlined" />
        <v-btn type="submit" block size="large" color="primary">Create account</v-btn>
      </v-form>
      <p class="auth-switch">Already have an account? <RouterLink to="/login">Sign in</RouterLink></p>
    </v-card>
  </div>
</template>
