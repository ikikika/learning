import { useEffect, useRef, useState, type FormEvent } from 'react'
import Markdown from 'react-markdown'
import { streamChat, type ChatMessage, type ChatSettings } from '../lib/chat'
import { useStoredState } from '../lib/storage'
import { useRecorder } from '../lib/useRecorder'
import type { Transcriber } from '../stt/useTranscriber'

const DEFAULT_SETTINGS: ChatSettings = { baseUrl: 'https://api.openai.com/v1', apiKey: '', model: '' }

type Props = { stt: Transcriber; transcript: string; online: boolean }

export function ChatPanel({ stt, transcript, online }: Props) {
  const [settings, setSettings] = useStoredState('chat.settings', DEFAULT_SETTINGS)
  const [messages, setMessages] = useStoredState<ChatMessage[]>('chat.messages', [])
  const [useTranscript, setUseTranscript] = useState(true)
  const [input, setInput] = useState('')
  const [sending, setSending] = useState(false)
  const [error, setError] = useState('')
  const abort = useRef<AbortController | null>(null)
  const log = useRef<HTMLDivElement>(null)

  const configured = Boolean(settings.baseUrl.trim() && settings.model.trim())

  useEffect(() => () => abort.current?.abort(), [])
  useEffect(() => {
    if (!online) abort.current?.abort()
  }, [online])
  useEffect(() => {
    log.current?.scrollTo({ top: log.current.scrollHeight })
  }, [messages])

  const { recording, toggle } = useRecorder(async (blob) => {
    try {
      const text = await stt.transcribe(blob)
      setInput((current) => `${current} ${text}`.trim())
    } catch (failure) {
      setError(failure instanceof Error ? failure.message : String(failure))
    }
  }, setError)

  const send = async (event: FormEvent) => {
    event.preventDefault()
    const content = input.trim()
    if (!content || sending || !online || !configured) return

    const history: ChatMessage[] = [...messages, { role: 'user', content }]
    const context: ChatMessage[] =
      useTranscript && transcript
        ? [{ role: 'system', content: `The user's speech transcript, for reference:\n\n${transcript}` }]
        : []
    setMessages(history)
    setInput('')
    setError('')
    setSending(true)
    const controller = new AbortController()
    abort.current = controller
    let reply = ''
    try {
      for await (const delta of streamChat(settings, [...context, ...history], controller.signal)) {
        reply += delta
        setMessages([...history, { role: 'assistant', content: reply }])
      }
    } catch (failure) {
      if (!controller.signal.aborted) {
        setError(failure instanceof Error ? failure.message : String(failure))
        if (!reply) {
          setMessages(messages)
          setInput(content)
        }
      }
    } finally {
      setSending(false)
    }
  }

  const field = (key: keyof ChatSettings, label: string, type = 'text', placeholder = '') => (
    <label>
      {label}
      <input
        type={type}
        value={settings[key]}
        placeholder={placeholder}
        autoComplete="off"
        onChange={(e) => setSettings({ ...settings, [key]: e.target.value })}
      />
    </label>
  )

  return (
    <section className="panel">
      <h2>AI chat</h2>
      <details open={!configured}>
        <summary>API settings</summary>
        {field('baseUrl', 'Base URL', 'url')}
        {field('model', 'Model name', 'text', 'e.g. gpt-4o-mini')}
        {field('apiKey', 'API key', 'password')}
        <small>
          The key is stored unencrypted in this browser and sent only to the base URL above. Don't use this on a
          shared computer.
        </small>
      </details>
      {!online && <p className="notice">You're offline. Chat resumes when the internet is back.</p>}
      <div className="log" ref={log} aria-live="polite">
        {messages.map((message, i) => (
          <div key={i} className={`message ${message.role}`}>
            <Markdown>{message.content}</Markdown>
          </div>
        ))}
      </div>
      {error && <p className="error" role="alert">{error}</p>}
      <form onSubmit={send}>
        <div className="row">
          <input
            className="grow"
            aria-label="Message"
            placeholder={configured ? 'Ask something…' : 'Add your API settings first'}
            value={input}
            onChange={(e) => setInput(e.target.value)}
          />
          <button type="button" className={recording ? 'danger' : ''} onClick={toggle} aria-label="Dictate message">
            {recording ? '■' : '🎤'}
          </button>
          {sending ? (
            <button type="button" onClick={() => abort.current?.abort()}>Stop</button>
          ) : (
            <button className="primary" disabled={!online || !configured || !input.trim()}>Send</button>
          )}
        </div>
      </form>
      <div className="row">
        <label className="check">
          <input type="checkbox" checked={useTranscript} onChange={(e) => setUseTranscript(e.target.checked)} />
          Share transcript with the AI
        </label>
        <button disabled={!messages.length || sending} onClick={() => setMessages([])}>Clear chat</button>
      </div>
    </section>
  )
}
