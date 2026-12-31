<script setup lang="ts">
import { computed, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { useTheme } from 'vuetify'
import { useAuthStore } from '@/stores/auth'

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()
const theme = useTheme()
const dark = computed(() => theme.global.current.value.dark)
const drawerOpen = ref(true)

function toggleTheme() {
  theme.global.name.value = dark.value ? 'light' : 'dark'
  localStorage.setItem('taskflow-theme', theme.global.name.value)
}

function logout() {
  auth.logout()
  router.push('/login')
}
</script>

<template>
  <v-app>
    <template v-if="route.meta.auth !== false">
      <v-app-bar flat height="64" border>
        <v-app-bar-nav-icon @click="drawerOpen = !drawerOpen" />
        <v-toolbar-title class="app-title">TaskFlow</v-toolbar-title>
        <v-spacer />
        <v-text-field
          density="compact"
          variant="solo-filled"
          flat
          hide-details
          prepend-inner-icon="mdi-magnify"
          placeholder="Search tasks..."
          class="top-search"
        />
        <v-btn icon="mdi-bell-outline" class="mx-2"><v-badge dot color="error" /></v-btn>
        <v-btn icon @click="toggleTheme">
          <v-icon>{{ dark ? 'mdi-weather-sunny' : 'mdi-weather-night' }}</v-icon>
        </v-btn>
        <v-menu>
          <template #activator="{ props }">
            <v-btn v-bind="props" class="ml-2" variant="text">
              <v-avatar size="34" color="primary">{{ auth.user?.avatar }}</v-avatar>
              <span class="ml-2 d-none d-sm-inline">{{ auth.user?.name }}</span>
              <v-icon end>mdi-chevron-down</v-icon>
            </v-btn>
          </template>
          <v-list>
            <v-list-item title="Settings" prepend-icon="mdi-cog" to="/settings" />
            <v-list-item title="Log out" prepend-icon="mdi-logout" @click="logout" />
          </v-list>
        </v-menu>
      </v-app-bar>

      <v-navigation-drawer :model-value="drawerOpen" rail width="224" location="left" border>
        <v-list nav density="comfortable" class="pa-3">
          <v-list-item prepend-icon="mdi-view-dashboard-outline" title="Dashboard" to="/dashboard" />
          <v-list-item prepend-icon="mdi-view-kanban-outline" title="Boards" to="/boards" />
          <v-list-item prepend-icon="mdi-bell-outline" title="Notifications" to="/settings" />
        </v-list>
      </v-navigation-drawer>
      <v-main>
        <div class="global-progress" v-if="false"><v-progress-linear indeterminate /></div>
        <RouterView />
      </v-main>
    </template>
    <RouterView v-else />
  </v-app>
</template>
