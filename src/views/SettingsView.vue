<script setup lang="ts">
import { ref } from 'vue'
import { useTheme } from 'vuetify'
import { useAuthStore } from '@/stores/auth'

const auth = useAuthStore()
const theme = useTheme()
const dark = ref(theme.global.name.value === 'dark')
const notifications = ref(true)

function setTheme() {
  theme.global.name.value = dark.value ? 'dark' : 'light'
  localStorage.setItem('taskflow-theme', theme.global.name.value)
}
</script>

<template>
  <v-container fluid class="page-container settings-page">
    <div class="page-heading"><div><h1>Settings</h1><p class="muted">Personalize your TaskFlow workspace</p></div></div>
    <v-row>
      <v-col cols="12" md="7">
        <v-card border elevation="0"><v-card-title>Profile</v-card-title><v-card-text><v-text-field :model-value="auth.user?.name" label="Full name" variant="outlined" /><v-text-field :model-value="auth.user?.email" label="Email" variant="outlined" /><v-btn color="primary">Save changes</v-btn></v-card-text></v-card>
      </v-col>
      <v-col cols="12" md="5">
        <v-card border elevation="0"><v-card-title>Preferences</v-card-title><v-card-text><v-switch v-model="dark" label="Dark theme" hide-details @update:model-value="setTheme" /><v-switch v-model="notifications" label="Desktop notifications" hide-details /></v-card-text></v-card>
      </v-col>
    </v-row>
  </v-container>
</template>
