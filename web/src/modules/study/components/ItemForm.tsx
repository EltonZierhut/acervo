import { useState } from 'react'
import type { FormEvent } from 'react'
import { KINDS, KIND_LABELS } from '../labels'
import type { Item, ItemInput, ItemKind } from '../types'

interface Props {
  item?: Item
  submitLabel: string
  onSubmit: (input: ItemInput) => Promise<void>
  onCancel?: () => void
}

// Cadastro e edição de um material da fila.
export function ItemForm({ item, submitLabel, onSubmit, onCancel }: Props) {
  const [kind, setKind] = useState<ItemKind>(item?.kind ?? 'article')
  const [title, setTitle] = useState(item?.title ?? '')
  const [url, setUrl] = useState(item?.url ?? '')
  const [exercise, setExercise] = useState(item?.exercise ?? '')
  const [closingQuestion, setClosingQuestion] = useState(item?.closing_question ?? '')
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const submit = async (event: FormEvent) => {
    event.preventDefault()
    if (!title.trim()) return
    setSaving(true)
    setError(null)
    try {
      await onSubmit({ kind, title, url, exercise, closing_question: closingQuestion })
      if (!item) {
        setTitle('')
        setUrl('')
        setExercise('')
        setClosingQuestion('')
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Não foi possível salvar o material')
    } finally {
      setSaving(false)
    }
  }

  return (
    <form className="form st-item-form" onSubmit={submit}>
      <div className="row">
        <label>
          Tipo
          <select value={kind} onChange={(e) => setKind(e.target.value as ItemKind)}>
            {KINDS.map((value) => <option key={value} value={value}>{KIND_LABELS[value]}</option>)}
          </select>
        </label>
        <label>
          Título
          <input value={title} onChange={(e) => setTitle(e.target.value)} maxLength={200} required
            placeholder="Ex.: Designing Data-Intensive Applications, cap. 5" />
        </label>
      </div>
      <label>
        Link <span className="muted small">(opcional)</span>
        <input type="url" value={url} onChange={(e) => setUrl(e.target.value)} maxLength={2000} placeholder="https://" />
      </label>
      <label>
        Exercício <span className="muted small">(opcional)</span>
        <textarea value={exercise} onChange={(e) => setExercise(e.target.value)} rows={2} maxLength={5000}
          placeholder="O que fazer na sessão além de ler" />
      </label>
      <label>
        Pergunta de fechamento <span className="muted small">(opcional)</span>
        <input value={closingQuestion} onChange={(e) => setClosingQuestion(e.target.value)} maxLength={1000}
          placeholder="Ex.: O que disso se aplica ao meu time?" />
      </label>
      {error && <p className="error">{error}</p>}
      <div className="actions st-actions">
        <button type="submit" className="btn primary" disabled={saving || !title.trim()}>{saving ? 'Salvando…' : submitLabel}</button>
        {onCancel && <button type="button" className="btn" onClick={onCancel}>Cancelar</button>}
      </div>
    </form>
  )
}
