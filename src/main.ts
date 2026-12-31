import { createApp } from 'vue'
import { createPinia } from 'pinia'
import { createVuetify } from 'vuetify'
import * as components from 'vuetify/components'
import * as directives from 'vuetify/directives'
import 'vuetify/styles'
import '@mdi/font/css/materialdesignicons.css'
import './assets/main.css'

import App from './App.vue'
import router from './router'

const app = createApp(App)
const vuetify = createVuetify({
  components,
  directives,
  theme: {
    defaultTheme: localStorage.getItem('taskflow-theme') === 'dark' ? 'dark' : 'light',
    themes: {
      light: { dark: false, colors: { primary: '#4f46e5', surface: '#ffffff', background: '#f6f7fb' } },
      dark: { dark: true, colors: { primary: '#818cf8', surface: '#171923', background: '#11121a' } },
    },
  },
})

app.use(createPinia())
app.use(router)
app.use(vuetify)

app.mount('#app')
