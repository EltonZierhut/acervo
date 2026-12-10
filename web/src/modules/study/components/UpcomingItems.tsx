import { KIND_LABELS } from '../labels'
import type { Item } from '../types'

// Próximos materiais da fila do tema do dia, para ver o que está programado.
export function UpcomingItems({ items }: { items: Item[] }) {
  if (items.length === 0) return null
  return (
    <div className="st-upcoming">
      <span className="muted small">Próximos da fila</span>
      <ol className="st-upcoming-list">
        {items.map((item) => (
          <li key={item.id}>
            <span className="badge">{KIND_LABELS[item.kind]}</span>
            <span className="st-upcoming-title">{item.url ? <a href={item.url} target="_blank" rel="noreferrer">{item.title}</a> : item.title}</span>
          </li>
        ))}
      </ol>
    </div>
  )
}
