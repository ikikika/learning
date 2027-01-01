import { useEffect, useState } from 'react'
import { registerSW } from 'virtual:pwa-register'
import { ChatPanel } from './components/ChatPanel'
import { TranscribePanel } from './components/TranscribePanel'
import { useStoredState } from './lib/storage'
import { useOnline } from './lib/useOnline'
import { useTranscriber } from './stt/useTranscriber'

registerSW()

export default function App() {
  const online = useOnline()
  const stt = useTranscriber()
  const [transcript, setTranscript] = useStoredState('transcript', '')
  const [cached, setCached] = useState(false)

  useEffect(() => {
    // Resolves once the service worker is active, which implies precaching has finished.
    void navigator.serviceWorker?.ready.then(() => setCached(true))
  }, [])

  return (
    <main>
      <header>
        <h1>Voice Scribe</h1>
        <div className="row">
          {cached && <span className="badge">App available offline</span>}
          <span className={`badge ${online ? 'ok' : 'warn'}`}>{online ? 'Online' : 'Offline'}</span>
        </div>
      </header>
      <div className="panels">
        <TranscribePanel stt={stt} transcript={transcript} setTranscript={setTranscript} />
        <ChatPanel stt={stt} transcript={transcript} online={online} />
      </div>
    </main>
  )
}
