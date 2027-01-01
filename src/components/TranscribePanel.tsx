import { useState } from 'react'
import { useRecorder } from '../lib/useRecorder'
import { LANGUAGES, MODELS } from '../stt/models'
import type { Transcriber } from '../stt/useTranscriber'

type Props = {
  stt: Transcriber
  transcript: string
  setTranscript: (update: (current: string) => string) => void
}

export function TranscribePanel({ stt, transcript, setTranscript }: Props) {
  const [notice, setNotice] = useState('')

  const run = async (blob: Blob) => {
    setNotice('')
    try {
      const text = await stt.transcribe(blob)
      if (text) setTranscript((current) => (current ? `${current}\n${text}` : text))
      else setNotice('No speech detected.')
    } catch {
      // The transcriber exposes the error message.
    }
  }
  const { recording, toggle } = useRecorder(run, setNotice)
  const multilingual = MODELS.find((m) => m.id === stt.model)?.multilingual

  const download = () => {
    const url = URL.createObjectURL(new Blob([transcript], { type: 'text/plain' }))
    const link = Object.assign(document.createElement('a'), { href: url, download: 'transcript.txt' })
    link.click()
    URL.revokeObjectURL(url)
  }

  return (
    <section className="panel">
      <h2>Transcribe</h2>
      <div className="row">
        <select aria-label="Model" value={stt.model} onChange={(e) => stt.setModel(e.target.value)}>
          {MODELS.map((m) => (
            <option key={m.id} value={m.id}>{m.label}</option>
          ))}
        </select>
        {multilingual && (
          <select aria-label="Language" value={stt.language} onChange={(e) => stt.setLanguage(e.target.value)}>
            {LANGUAGES.map((language) => (
              <option key={language}>{language}</option>
            ))}
          </select>
        )}
        <button onClick={stt.load} disabled={stt.ready || stt.progress !== null}>
          {stt.ready ? '✓ Model ready' : 'Download / load model'}
        </button>
      </div>
      {stt.progress !== null && (
        <progress aria-label="Model loading" max={100} value={stt.progress} />
      )}
      <div className="row">
        <button className={recording ? 'danger' : 'primary'} onClick={toggle}>
          {recording ? '■ Stop' : '● Record'}
        </button>
        <label className="button">
          Upload audio
          <input
            type="file"
            accept="audio/*,video/*"
            hidden
            onChange={(e) => {
              const file = e.target.files?.[0]
              if (file) void run(file)
              e.target.value = ''
            }}
          />
        </label>
        <span role="status">{recording ? 'Recording…' : stt.busy ? 'Transcribing…' : notice}</span>
      </div>
      {stt.error && <p className="error" role="alert">{stt.error}</p>}
      <textarea
        aria-label="Transcript"
        placeholder="Your transcript appears here. It stays on this device."
        value={transcript}
        onChange={(e) => setTranscript(() => e.target.value)}
      />
      <div className="row">
        <button disabled={!transcript} onClick={() => void navigator.clipboard.writeText(transcript)}>Copy</button>
        <button disabled={!transcript} onClick={download}>Save .txt</button>
        <button disabled={!transcript} onClick={() => confirm('Clear the transcript?') && setTranscript(() => '')}>
          Clear
        </button>
      </div>
    </section>
  )
}
