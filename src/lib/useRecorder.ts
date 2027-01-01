import { useEffect, useRef, useState } from 'react'

export function useRecorder(onRecording: (blob: Blob) => void, onError: (message: string) => void) {
  const [recording, setRecording] = useState(false)
  const recorder = useRef<MediaRecorder | null>(null)
  const starting = useRef(false)
  const mounted = useRef(true)

  useEffect(() => {
    mounted.current = true
    return () => {
      mounted.current = false
      if (recorder.current?.state === 'recording') {
        recorder.current.onstop = null
        recorder.current.stop()
        recorder.current.stream.getTracks().forEach((t) => t.stop())
      }
    }
  }, [])

  const start = async () => {
    if (starting.current || recorder.current?.state === 'recording') return
    starting.current = true
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true })
      if (!mounted.current) {
        stream.getTracks().forEach((t) => t.stop())
        return
      }
      const chunks: Blob[] = []
      const media = new MediaRecorder(stream)
      media.ondataavailable = (e) => chunks.push(e.data)
      media.onstop = () => {
        stream.getTracks().forEach((t) => t.stop())
        setRecording(false)
        onRecording(new Blob(chunks, { type: media.mimeType }))
      }
      media.start()
      recorder.current = media
      setRecording(true)
    } catch (error) {
      onError(`Microphone unavailable: ${error instanceof Error ? error.message : error}`)
    } finally {
      starting.current = false
    }
  }

  const stop = () => {
    if (recorder.current?.state === 'recording') recorder.current.stop()
  }

  return { recording, toggle: recording ? stop : start }
}
