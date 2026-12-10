import { useState } from 'react'
import type { FormEvent } from 'react'
import type { FinishInput } from '../types'
import { RatingPicker } from './RatingPicker'

interface Props {
  hasItem: boolean
  closingQuestion: string | null
  onSubmit: (input: FinishInput) => Promise<void>
  onCancel: () => void
}

// Fechamento da sessão: o aprendizado em uma linha (obrigatório), a nota e se o material terminou.
export function FinishForm({ hasItem, closingQuestion, onSubmit, onCancel }: Props) {
  const [learning, setLearning] = useState('')
  const [rating, setRating] = useState<number | null>(null)
  const [itemDone, setItemDone] = useState(false)
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const submit = async (event: FormEvent) => {
    event.preventDefault()
    if (!learning.trim()) {
      setError('Escreva o que você aprendeu para encerrar.')
      return
    }
    setSaving(true)
    setError(null)
    try {
      await onSubmit({ learning, rating, item_done: itemDone })
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Não foi possível encerrar a sessão')
      setSaving(false)
    }
  }

  return (
    <form className="form card st-finish" onSubmit={submit}>
      <h2>Encerrar a sessão</h2>
      {closingQuestion && <p className="st-question"><strong>Pergunta de fechamento:</strong> {closingQuestion}</p>}
      <label>
        O que você aprendeu?
        <textarea value={learning} onChange={(e) => setLearning(e.target.value)} rows={3} maxLength={1000} autoFocus
          placeholder="Uma linha basta: a ideia principal que você leva desta sessão" />
      </label>
      <div className="label-block">
        <span className="st-label">Como foi a sessão? <span className="muted small">(opcional)</span></span>
        <RatingPicker value={rating} onChange={setRating} />
      </div>
      {hasItem && (
        <label className="check st-check">
          <input type="checkbox" checked={itemDone} onChange={(e) => setItemDone(e.target.checked)} />
          Terminei este material (sai da fila)
        </label>
      )}
      {error && <p className="error">{error}</p>}
      <div className="actions st-actions">
        <button type="submit" className="btn primary" disabled={saving}>{saving ? 'Salvando…' : 'Concluir sessão'}</button>
        <button type="button" className="btn" onClick={onCancel} disabled={saving}>Voltar ao timer</button>
      </div>
    </form>
  )
}
