import { useCallback, useEffect, useRef, useState } from 'react'
import { decodeAudio } from '../lib/audio'
import { useStoredState } from '../lib/storage'
import { LANGUAGES, MODELS, type WorkerRequest, type WorkerResponse } from './models'

type Pending = { resolve: (text: string) => void; reject: (error: Error) => void }

export function useTranscriber() {
  const [model, setModel] = useStoredState<string>('stt.model', MODELS[0].id)
  const [language, setLanguage] = useStoredState<string>('stt.language', LANGUAGES[0])
  const [progress, setProgress] = useState<number | null>(null)
  const [readyModel, setReadyModel] = useState<string | null>(null)
  const [busy, setBusy] = useState(0)
  const [error, setError] = useState('')
  const workerRef = useRef<Worker | null>(null)
  const pending = useRef(new Map<number, Pending>())
  const nextId = useRef(0)

  const getWorker = useCallback(() => {
    if (workerRef.current) return workerRef.current
    const worker = new Worker(new URL('./whisper.worker.ts', import.meta.url), { type: 'module' })
    worker.onmessage = ({ data }: MessageEvent<WorkerResponse>) => {
      if (data.type === 'progress') setProgress(data.percent)
      else if (data.type === 'ready') {
        setProgress(null)
        setReadyModel(data.model)
      } else if (data.type === 'result') {
        pending.current.get(data.id)?.resolve(data.text)
        pending.current.delete(data.id)
      } else {
        setProgress(null)
        const message = navigator.onLine
          ? data.message
          : `${data.message} (You are offline: each model must be downloaded once while online.)`
        setError(message)
        if (data.id !== undefined) {
          pending.current.get(data.id)?.reject(new Error(message))
          pending.current.delete(data.id)
        }
      }
    }
    worker.onerror = (event) => {
      const failure = new Error(event.message || 'The transcription worker crashed.')
      setError(failure.message)
      setProgress(null)
      pending.current.forEach((p) => p.reject(failure))
      pending.current.clear()
      worker.terminate()
      workerRef.current = null
    }
    workerRef.current = worker
    return worker
  }, [])

  useEffect(
    () => () => {
      workerRef.current?.terminate()
      workerRef.current = null
    },
    [],
  )

  const load = useCallback(() => {
    setError('')
    setProgress(0)
    void navigator.storage?.persist?.()
    getWorker().postMessage({ type: 'load', model } satisfies WorkerRequest)
  }, [getWorker, model])

  const transcribe = useCallback(
    async (blob: Blob) => {
      setError('')
      setBusy((n) => n + 1)
      try {
        const audio = await decodeAudio(blob).catch(() => {
          const failure = new Error('Could not decode that audio.')
          setError(failure.message)
          throw failure
        })
        const id = nextId.current++
        const multilingual = MODELS.find((m) => m.id === model)?.multilingual
        return await new Promise<string>((resolve, reject) => {
          pending.current.set(id, { resolve, reject })
          getWorker().postMessage(
            { type: 'transcribe', id, model, audio, language: multilingual ? language : undefined } satisfies WorkerRequest,
            [audio.buffer],
          )
        })
      } finally {
        setBusy((n) => n - 1)
      }
    },
    [getWorker, model, language],
  )

  return {
    model, setModel, language, setLanguage, progress, error, load, transcribe,
    busy: busy > 0,
    ready: readyModel === model,
  }
}

export type Transcriber = ReturnType<typeof useTranscriber>
