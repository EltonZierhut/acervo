import { api } from '../../core/api'
import type {
  FinishInput, Item, ItemInput, Paginated, Progress, Session, Settings, Today, Topic, TopicInput,
} from './types'

const base = '/study'

export const studyApi = {
  today: () => api.get<Today>(`${base}/today`),
  skip: (freeDay: boolean) => api.post<Today>(`${base}/today/skip`, { free_day: freeDay }),

  listSessions: (params: { q?: string; page?: number }) => api.get<Paginated<Session>>(`${base}/sessions`, params),
  start: (topicId: number, itemId?: number | null) =>
    api.post<Session>(`${base}/sessions`, { session: { topic_id: topicId, item_id: itemId ?? undefined } }),
  pause: (id: number) => api.post<Session>(`${base}/sessions/${id}/pause`, {}),
  resume: (id: number) => api.post<Session>(`${base}/sessions/${id}/resume`, {}),
  finish: (id: number, input: FinishInput) =>
    api.post<{ session: Session; progress: Progress }>(`${base}/sessions/${id}/finish`, { session: input }),
  changeItem: (id: number, itemId: number) => api.post<Session>(`${base}/sessions/${id}/change_item`, { item_id: itemId }),
  updateSession: (id: number, input: { learning?: string; rating?: number | null }) =>
    api.patch<Session>(`${base}/sessions/${id}`, { session: input }),
  deleteSession: (id: number) => api.delete(`${base}/sessions/${id}`),

  listTopics: () => api.get<{ data: Topic[] }>(`${base}/topics`).then((r) => r.data),
  createTopic: (topic: TopicInput) => api.post<Topic>(`${base}/topics`, { topic }),
  updateTopic: (id: number, topic: TopicInput) => api.patch<Topic>(`${base}/topics/${id}`, { topic }),
  deleteTopic: (id: number) => api.delete(`${base}/topics/${id}`),
  moveTopic: (id: number, direction: 'up' | 'down') =>
    api.post<{ data: Topic[] }>(`${base}/topics/${id}/move`, { direction }).then((r) => r.data),
  createDefaultTrack: () => api.post<{ data: Topic[] }>(`${base}/topics/defaults`, {}).then((r) => r.data),

  listItems: (topicId: number) => api.get<{ data: Item[] }>(`${base}/topics/${topicId}/items`).then((r) => r.data),
  createItem: (topicId: number, item: ItemInput) => api.post<Item>(`${base}/topics/${topicId}/items`, { item }),
  updateItem: (id: number, item: ItemInput) => api.patch<Item>(`${base}/items/${id}`, { item }),
  deleteItem: (id: number) => api.delete(`${base}/items/${id}`),
  moveItem: (id: number, direction: 'up' | 'down') =>
    api.post<{ data: Item[] }>(`${base}/items/${id}/move`, { direction }).then((r) => r.data),

  getSettings: () => api.get<Settings>(`${base}/settings`),
  updateSettings: (settings: Partial<Settings>) => api.patch<Settings>(`${base}/settings`, { settings }),
}
