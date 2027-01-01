export const MODELS = [
  { id: 'onnx-community/whisper-tiny.en', label: 'Tiny, English (fastest, ~40 MB)', multilingual: false },
  { id: 'onnx-community/whisper-base.en', label: 'Base, English (~80 MB)', multilingual: false },
  { id: 'onnx-community/whisper-base', label: 'Base, multilingual (~80 MB)', multilingual: true },
  { id: 'onnx-community/whisper-small', label: 'Small, multilingual (most accurate, ~250 MB)', multilingual: true },
] as const

export const LANGUAGES = [
  'english', 'spanish', 'french', 'german', 'italian', 'portuguese', 'dutch',
  'hindi', 'arabic', 'chinese', 'japanese', 'korean', 'russian', 'malay', 'indonesian', 'tamil',
]

export type WorkerRequest =
  | { type: 'load'; model: string }
  | { type: 'transcribe'; id: number; model: string; language?: string; audio: Float32Array }

export type WorkerResponse =
  | { type: 'progress'; percent: number }
  | { type: 'ready'; model: string }
  | { type: 'result'; id: number; text: string }
  | { type: 'error'; id?: number; message: string }
