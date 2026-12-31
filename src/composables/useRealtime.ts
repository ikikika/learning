import { onBeforeUnmount, ref } from 'vue'

export function useRealtime(boardId: string) {
  const channel = new BroadcastChannel(`taskflow:${boardId}`)
  const presence = ref(['Alex Morgan', 'Sam Lee'])

  function broadcast(event: unknown) {
    channel.postMessage(event)
  }

  onBeforeUnmount(() => channel.close())
  return { presence, broadcast }
}
