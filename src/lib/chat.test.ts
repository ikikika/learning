import { expect, test } from 'vitest'
import { parseSSE } from './chat'

function streamOf(...parts: string[]) {
  return new ReadableStream<Uint8Array>({
    start(controller) {
      for (const part of parts) controller.enqueue(new TextEncoder().encode(part))
      controller.close()
    },
  })
}

async function collect(stream: ReadableStream<Uint8Array>) {
  let text = ''
  for await (const delta of parseSSE(stream)) text += delta
  return text
}

const event = (content: string) => `data: ${JSON.stringify({ choices: [{ delta: { content } }] })}\r\n\r\n`

test('joins deltas split across network chunks and stops at [DONE]', async () => {
  const body = `: keep-alive\n\n${event('Hel')}${event('lo')}data: [DONE]\n\n${event('ignored')}`
  expect(await collect(streamOf(body.slice(0, 30), body.slice(30, 61), body.slice(61)))).toBe('Hello')
})

test('reads a final event without a trailing newline', async () => {
  expect(await collect(streamOf(event('end').trimEnd()))).toBe('end')
})

test('surfaces errors sent mid-stream', async () => {
  await expect(collect(streamOf('data: {"error":{"message":"quota"}}\n'))).rejects.toThrow('quota')
})
