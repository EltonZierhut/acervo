import { KIND_LABELS } from '../labels'
import type { Item } from '../types'

// Material da sessão: tipo, título (com link), exercício e pergunta de fechamento.
export function ItemDetails({ item }: { item: Item }) {
  return (
    <div className="st-item-details">
      <div className="meta">
        <span className="badge">{KIND_LABELS[item.kind]}</span>
      </div>
      <p className="st-item-title">
        {item.url ? <a href={item.url} target="_blank" rel="noreferrer">{item.title}</a> : item.title}
      </p>
      {item.exercise && <p className="st-text"><strong>Exercício:</strong> {item.exercise}</p>}
      {item.closing_question && <p className="st-text"><strong>Pergunta de fechamento:</strong> {item.closing_question}</p>}
    </div>
  )
}
