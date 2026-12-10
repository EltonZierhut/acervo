import { useEffect } from 'react'

// Mantém a tela acesa enquanto `active` for verdadeiro, quando o navegador oferece a Wake Lock API.
// O navegador solta a trava ao esconder a aba; ela é pedida de novo ao voltar.
export function useWakeLock(active: boolean) {
  useEffect(() => {
    if (!active || !('wakeLock' in navigator)) return
    let lock: WakeLockSentinel | null = null
    let cancelled = false

    const request = () => {
      if (document.visibilityState !== 'visible') return
      navigator.wakeLock.request('screen')
        .then((sentinel) => {
          if (cancelled) void sentinel.release()
          else lock = sentinel
        })
        .catch(() => { /* sem permissão ou sem suporte: segue sem travar a tela */ })
    }
    request()
    document.addEventListener('visibilitychange', request)
    return () => {
      cancelled = true
      document.removeEventListener('visibilitychange', request)
      void lock?.release()
    }
  }, [active])
}
