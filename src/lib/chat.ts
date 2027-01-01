export type ChatMessage = { role: 'system' | 'user' | 'assistant'; content: string }
export type ChatSettings = { baseUrl: string; apiKey: string; model: string }

/** Yields the text deltas of an OpenAI-style server-sent event stream. */
export async function* parseSSE(stream: ReadableStream<Uint8Array>): AsyncGenerator<string> {
  const reader = stream.getReader()
  const decoder = new TextDecoder()
  let buffer = ''
  try {
    for (;;) {
      const { done, value } = await reader.read()
      buffer += done ? decoder.decode() + '\n' : decoder.decode(value, { stream: true })
      const lines = buffer.split('\n')
      buffer = lines.pop()!
      for (const line of lines) {
        if (!line.startsWith('data:')) continue
        const data = line.slice(5).trim()
        if (data === '[DONE]') return
        if (!data) continue
        const event = JSON.parse(data)
        if (event.error) throw new Error(event.error.message ?? 'The provider returned an error.')
        const delta = event.choices?.[0]?.delta?.content
        if (delta) yield delta
      }
      if (done) return
    }
  } finally {
    await reader.cancel().catch(() => {})
  }
}

export async function* streamChat(
  settings: ChatSettings,
  messages: ChatMessage[],
  signal: AbortSignal,
): AsyncGenerator<string> {
  const response = await fetch(`${settings.baseUrl.trim().replace(/\/+$/, '')}/chat/completions`, {
    method: 'POST',
    signal,
    headers: {
      'Content-Type': 'application/json',
      ...(settings.apiKey ? { Authorization: `Bearer ${settings.apiKey.trim()}` } : {}),
    },
    body: JSON.stringify({ model: settings.model.trim(), messages, stream: true }),
  })
  if (!response.ok || !response.body) {
    const detail = await response.text().catch(() => '')
    throw new Error(`Request failed (${response.status}). ${detail.slice(0, 300)}`)
  }
  yield* parseSSE(response.body)
}
