import type { ItemKind, Session } from './types'

export const KIND_LABELS: Record<ItemKind, string> = {
  book: 'Livro',
  article: 'Artigo',
  video: 'Vídeo',
  course: 'Curso',
  exercise: 'Exercício',
  real_case: 'Caso real',
  other: 'Outro',
}

export const KINDS = Object.keys(KIND_LABELS) as ItemKind[]

// 0 = domingo … 6 = sábado; a semana aparece de segunda a domingo.
export const WEEKDAYS = [
  { value: 1, short: 'Seg', long: 'segunda' },
  { value: 2, short: 'Ter', long: 'terça' },
  { value: 3, short: 'Qua', long: 'quarta' },
  { value: 4, short: 'Qui', long: 'quinta' },
  { value: 5, short: 'Sex', long: 'sexta' },
  { value: 6, short: 'Sáb', long: 'sábado' },
  { value: 0, short: 'Dom', long: 'domingo' },
]

export function weekdaysLabel(days: number[]) {
  if (days.length === 0) return 'Sem dia definido'
  return WEEKDAYS.filter((d) => days.includes(d.value)).map((d) => d.short).join(', ')
}

export function sessionStatusLabel(session: Session) {
  if (session.status === 'done') return 'Concluída'
  if (session.status === 'in_progress') return 'Em andamento'
  return session.free_day ? 'Folga' : 'Pulada'
}

// Datas "YYYY-MM-DD" da API são dias, não instantes: montar no fuso local evita voltar um dia.
export function formatDay(value: string, options: Intl.DateTimeFormatOptions = { weekday: 'short', day: '2-digit', month: '2-digit' }) {
  const [year, month, day] = value.split('-').map(Number)
  return new Date(year, month - 1, day).toLocaleDateString('pt-BR', options)
}

export function formatClock(totalSeconds: number) {
  const sign = totalSeconds < 0 ? '-' : ''
  const abs = Math.abs(Math.trunc(totalSeconds))
  const hours = Math.floor(abs / 3600)
  const minutes = Math.floor((abs % 3600) / 60)
  const seconds = abs % 60
  const mm = String(minutes).padStart(hours > 0 ? 2 : 1, '0')
  const ss = String(seconds).padStart(2, '0')
  return hours > 0 ? `${sign}${hours}:${mm}:${ss}` : `${sign}${mm}:${ss}`
}

export function formatMinutes(seconds: number) {
  const minutes = Math.round(seconds / 60)
  if (minutes < 60) return `${minutes} min`
  const hours = Math.floor(minutes / 60)
  const rest = minutes % 60
  return rest === 0 ? `${hours} h` : `${hours} h ${rest} min`
}

export function plural(count: number, one: string, many: string) {
  return `${count} ${count === 1 ? one : many}`
}

// Tempo estudado agora: o acumulado mais o trecho que está correndo.
export function secondsStudied(session: Pick<Session, 'elapsed_seconds' | 'running_since'>, now = Date.now()) {
  if (!session.running_since) return session.elapsed_seconds
  return session.elapsed_seconds + Math.max(0, Math.floor((now - new Date(session.running_since).getTime()) / 1000))
}
