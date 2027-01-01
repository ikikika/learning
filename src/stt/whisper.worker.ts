import { env, pipeline, type AutomaticSpeechRecognitionPipeline } from '@huggingface/transformers'
import mjsUrl from 'onnxruntime-web/ort-wasm-simd-threaded.asyncify.mjs?url'
import wasmUrl from 'onnxruntime-web/ort-wasm-simd-threaded.asyncify.wasm?url'
import type { WorkerRequest, WorkerResponse } from './models'

// Serve the runtime from our own origin (precached by the service worker) instead of a CDN.
env.backends.onnx.wasm!.wasmPaths = { mjs: mjsUrl, wasm: wasmUrl }
env.useWasmCache = false
env.allowLocalModels = false

let loaded: { model: string; pipe: Promise<AutomaticSpeechRecognitionPipeline> } | null = null

const post = (message: WorkerResponse) => self.postMessage(message)

function load(model: string) {
  if (loaded?.model === model) return loaded.pipe
  const previous = loaded?.pipe
  const pipe = (async () => {
    await previous?.then((p) => p.dispose()).catch(() => {})
    return pipeline('automatic-speech-recognition', model, {
      device: 'wasm',
      dtype: 'q8',
      progress_callback: (info) => {
        if (info.status === 'progress_total') post({ type: 'progress', percent: info.progress })
      },
    })
  })()
  loaded = { model, pipe }
  pipe.catch(() => {
    if (loaded?.pipe === pipe) loaded = null
  })
  return pipe
}

async function handle(request: WorkerRequest) {
  try {
    const pipe = await load(request.model)
    post({ type: 'ready', model: request.model })
    if (request.type === 'load') return

    const output = await pipe(request.audio, {
      chunk_length_s: 30,
      stride_length_s: 5,
      ...(request.language ? { language: request.language, task: 'transcribe' } : {}),
    })
    const text = (Array.isArray(output) ? output.map((o) => o.text).join(' ') : output.text).trim()
    post({ type: 'result', id: request.id, text })
  } catch (error) {
    post({
      type: 'error',
      id: request.type === 'transcribe' ? request.id : undefined,
      message: error instanceof Error ? error.message : String(error),
    })
  }
}

// Requests run one at a time so a model is never disposed while it is in use.
let queue = Promise.resolve()
self.onmessage = (event: MessageEvent<WorkerRequest>) => {
  queue = queue.then(() => handle(event.data))
}
