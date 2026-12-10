// Tipos do módulo Estudos, iguais ao JSON de specs/011-study-module/contracts/study-api.md.

export type ItemKind = 'book' | 'article' | 'video' | 'course' | 'exercise' | 'real_case' | 'other'
export type SessionStatus = 'in_progress' | 'done' | 'skipped'

export interface Topic {
  id: number
  name: string
  focus: string | null
  weekdays: number[]
  position: number
  pending_items: number
  last_studied_on: string | null
  created_at: string
  updated_at: string
}

export interface TopicInput {
  name?: string
  focus?: string
  weekdays?: number[]
}

export interface Item {
  id: number
  topic_id: number
  kind: ItemKind
  title: string
  url: string | null
  exercise: string | null
  closing_question: string | null
  position: number
  done_at: string | null
  created_at: string
  updated_at: string
}

export interface ItemInput {
  kind?: ItemKind
  title?: string
  url?: string
  exercise?: string
  closing_question?: string
  done?: boolean
}

export interface Session {
  id: number
  study_date: string
  status: SessionStatus
  topic_id: number | null
  topic_name: string | null
  item_id: number | null
  item_title: string | null
  item: Item | null
  elapsed_seconds: number
  running_since: string | null
  finished_at: string | null
  learning: string | null
  rating: number | null
  free_day: boolean
  counts: boolean
  created_at: string
  updated_at: string
}

export interface Progress {
  streak: number
  week_done: number
  week_goal: number
  free_days_left: number
  min_minutes: number
}

export interface Settings {
  daily_minutes: number
  weekly_goal: number
  count_weekends: boolean
  free_days_per_month: number
}

export interface Today {
  study_date: string
  session: Session | null
  suggestion: { topic: Topic; item: Item | null } | null
  upcoming: Item[]
  topics_count: number
  progress: Progress
  settings: Settings
}

export interface FinishInput {
  learning: string
  rating: number | null
  item_done: boolean
}

export interface Paginated<T> {
  data: T[]
  meta: { page: number; per_page: number; total: number; total_pages: number }
}
