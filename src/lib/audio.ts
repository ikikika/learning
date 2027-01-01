export const SAMPLE_RATE = 16_000

export function mixToMono(channels: Float32Array[]): Float32Array {
  if (channels.length === 1) return channels[0].slice()
  const mono = new Float32Array(channels[0]?.length ?? 0)
  for (const channel of channels) {
    for (let i = 0; i < mono.length; i++) mono[i] += channel[i] / channels.length
  }
  return mono
}

/** Decodes recorded or uploaded audio into the 16 kHz mono PCM that Whisper expects. */
export async function decodeAudio(blob: Blob): Promise<Float32Array> {
  const context = new AudioContext({ sampleRate: SAMPLE_RATE })
  try {
    const buffer = await context.decodeAudioData(await blob.arrayBuffer())
    return mixToMono(
      Array.from({ length: buffer.numberOfChannels }, (_, i) => buffer.getChannelData(i)),
    )
  } finally {
    await context.close()
  }
}
