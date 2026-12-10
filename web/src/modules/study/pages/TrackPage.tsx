import { useCallback, useEffect, useState } from 'react'
import type { FormEvent } from 'react'
import { useAsync } from '../../../core/hooks'
import { studyApi } from '../api'
import { ItemForm } from '../components/ItemForm'
import { StudyNav } from '../components/StudyNav'
import { WeekdayPicker } from '../components/WeekdayPicker'
import { KIND_LABELS, formatDay, plural, weekdaysLabel } from '../labels'
import type { Item, ItemInput, Topic } from '../types'

// Trilha: temas com os dias da semana e a fila de materiais de cada um (spec 011, História 2).
export function TrackPage() {
  const topics = useAsync(() => studyApi.listTopics(), [])
  const [error, setError] = useState<string | null>(null)
  const current = topics.data

  const act = async (action: () => Promise<unknown>) => {
    setError(null)
    try {
      await action()
      topics.reload()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Algo deu errado')
    }
  }

  return (
    <section className="st-page">
      <header className="page-header">
        <h1>Estudos</h1>
      </header>
      <StudyNav />

      <NewTopic onCreated={topics.reload} />

      {(error || topics.error) && <p className="error">{error ?? topics.error}</p>}
      {topics.loading && !current && <p className="muted">Carregando…</p>}

      {current && current.length === 0 && (
        <div className="empty st-empty">
          <p>Sua trilha está vazia. Crie temas acima ou comece pela trilha pronta, com um tema por dia útil.</p>
          <button type="button" className="btn primary" onClick={() => void act(() => studyApi.createDefaultTrack())}>
            Usar trilha rumo a staff
          </button>
        </div>
      )}

      <ul className="card-list">
        {current?.map((topic, index) => (
          <TopicCard key={topic.id} topic={topic} first={index === 0} last={index === current.length - 1}
            onMove={(direction) => void act(() => studyApi.moveTopic(topic.id, direction))}
            onChanged={topics.reload} />
        ))}
      </ul>
    </section>
  )
}

function NewTopic({ onCreated }: { onCreated: () => void }) {
  const [name, setName] = useState('')
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const submit = async (event: FormEvent) => {
    event.preventDefault()
    if (!name.trim()) return
    setSaving(true)
    setError(null)
    try {
      await studyApi.createTopic({ name })
      setName('')
      onCreated()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Não foi possível criar o tema')
    } finally {
      setSaving(false)
    }
  }

  return (
    <form className="quick-add card" onSubmit={submit}>
      <div className="quick-add-row">
        <input value={name} onChange={(e) => setName(e.target.value)} placeholder="Novo tema (ex.: Observabilidade)"
          aria-label="Nome do novo tema" maxLength={100} />
        <button type="submit" className="btn primary" disabled={saving || !name.trim()}>Criar</button>
      </div>
      {error && <p className="error">{error}</p>}
    </form>
  )
}

interface TopicCardProps {
  topic: Topic
  first: boolean
  last: boolean
  onMove: (direction: 'up' | 'down') => void
  onChanged: () => void
}

function TopicCard({ topic, first, last, onMove, onChanged }: TopicCardProps) {
  const [open, setOpen] = useState(false)

  return (
    <li className="card st-topic">
      <div className="st-topic-head">
        <div className="st-topic-main">
          <button type="button" className="st-topic-name" aria-expanded={open} onClick={() => setOpen(!open)}>
            {topic.name}
          </button>
          <div className="meta">
            <span className="badge">{weekdaysLabel(topic.weekdays)}</span>
            <span className="muted small">{plural(topic.pending_items, 'material na fila', 'materiais na fila')}</span>
            {topic.last_studied_on && <span className="muted small">último estudo: {formatDay(topic.last_studied_on)}</span>}
          </div>
          {topic.focus && !open && <p className="description clamp">{topic.focus}</p>}
        </div>
        <div className="st-order">
          <button type="button" className="small-btn" aria-label={`Subir ${topic.name}`} disabled={first} onClick={() => onMove('up')}>↑</button>
          <button type="button" className="small-btn" aria-label={`Descer ${topic.name}`} disabled={last} onClick={() => onMove('down')}>↓</button>
        </div>
      </div>
      {open && (
        <>
          <TopicForm topic={topic} onSaved={onChanged} />
          <ItemQueue topic={topic} onChanged={onChanged} />
        </>
      )}
      <button type="button" className="link-button small st-toggle" onClick={() => setOpen(!open)}>
        {open ? 'Fechar' : 'Editar e ver materiais'}
      </button>
    </li>
  )
}

function TopicForm({ topic, onSaved }: { topic: Topic; onSaved: () => void }) {
  const [name, setName] = useState(topic.name)
  const [focus, setFocus] = useState(topic.focus ?? '')
  const [weekdays, setWeekdays] = useState(topic.weekdays)
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const submit = async (event: FormEvent) => {
    event.preventDefault()
    setSaving(true)
    setError(null)
    try {
      await studyApi.updateTopic(topic.id, { name, focus, weekdays })
      onSaved()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Não foi possível salvar o tema')
    } finally {
      setSaving(false)
    }
  }

  const remove = async () => {
    if (!window.confirm(`Apagar o tema "${topic.name}" e os materiais dele? As sessões continuam no histórico.`)) return
    try {
      await studyApi.deleteTopic(topic.id)
      onSaved()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Não foi possível apagar o tema')
    }
  }

  return (
    <form className="form st-topic-form" onSubmit={submit}>
      <label>
        Nome
        <input value={name} onChange={(e) => setName(e.target.value)} maxLength={100} required />
      </label>
      <label>
        Foco <span className="muted small">(opcional)</span>
        <textarea value={focus} onChange={(e) => setFocus(e.target.value)} rows={2} maxLength={2000} />
      </label>
      <div className="label-block">
        <span className="st-label">Dias da semana</span>
        <WeekdayPicker value={weekdays} onChange={setWeekdays} />
      </div>
      {error && <p className="error">{error}</p>}
      <div className="actions st-actions">
        <button type="submit" className="btn primary" disabled={saving || !name.trim()}>{saving ? 'Salvando…' : 'Salvar tema'}</button>
        <button type="button" className="btn danger" onClick={() => void remove()}>Apagar tema</button>
      </div>
    </form>
  )
}

// Fila de materiais do tema: pendentes na ordem (subir/descer), depois os concluídos.
function ItemQueue({ topic, onChanged }: { topic: Topic; onChanged: () => void }) {
  const [items, setItems] = useState<Item[] | null>(null)
  const [editing, setEditing] = useState<number | null>(null)
  const [error, setError] = useState<string | null>(null)

  const load = useCallback(() => {
    studyApi.listItems(topic.id).then(setItems).catch((err: Error) => setError(err.message))
  }, [topic.id])

  useEffect(() => load(), [load])

  const act = async (action: () => Promise<Item[] | unknown>) => {
    setError(null)
    try {
      const result = await action()
      if (Array.isArray(result)) setItems(result as Item[])
      else load()
      onChanged()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Algo deu errado')
    }
  }

  const pending = items?.filter((item) => !item.done_at) ?? []
  const done = items?.filter((item) => item.done_at) ?? []

  const create = async (input: ItemInput) => {
    await studyApi.createItem(topic.id, input)
    load()
    onChanged()
  }

  return (
    <div className="st-queue">
      <h3>Fila de materiais</h3>
      {error && <p className="error">{error}</p>}
      {!items && !error && <p className="muted small">Carregando…</p>}
      {items && pending.length === 0 && <p className="muted small">Nenhum material pendente. A sessão deste tema vira estudo livre.</p>}

      <ol className="st-items">
        {pending.map((item, index) => (
          <li key={item.id} className="st-item">
            {editing === item.id ? (
              <ItemForm item={item} submitLabel="Salvar material" onCancel={() => setEditing(null)}
                onSubmit={async (input) => {
                  await studyApi.updateItem(item.id, input)
                  setEditing(null)
                  load()
                }} />
            ) : (
              <>
                <div className="st-item-main">
                  <span className="badge">{KIND_LABELS[item.kind]}</span>
                  <span className="st-item-title">{item.url ? <a href={item.url} target="_blank" rel="noreferrer">{item.title}</a> : item.title}</span>
                </div>
                <div className="st-item-actions">
                  <button type="button" className="small-btn" aria-label={`Subir ${item.title}`} disabled={index === 0}
                    onClick={() => void act(() => studyApi.moveItem(item.id, 'up'))}>↑</button>
                  <button type="button" className="small-btn" aria-label={`Descer ${item.title}`} disabled={index === pending.length - 1}
                    onClick={() => void act(() => studyApi.moveItem(item.id, 'down'))}>↓</button>
                  <button type="button" className="small-btn" onClick={() => void act(() => studyApi.updateItem(item.id, { done: true }))}>Concluir</button>
                  <button type="button" className="small-btn" onClick={() => setEditing(item.id)}>Editar</button>
                  <button type="button" className="small-btn danger" onClick={() => {
                    if (window.confirm(`Apagar "${item.title}"?`)) void act(() => studyApi.deleteItem(item.id))
                  }}>Apagar</button>
                </div>
              </>
            )}
          </li>
        ))}
      </ol>

      <details className="st-add-item">
        <summary>Adicionar material</summary>
        <ItemForm submitLabel="Adicionar à fila" onSubmit={create} />
      </details>

      {done.length > 0 && (
        <details className="st-done-items">
          <summary>{plural(done.length, 'concluído', 'concluídos')}</summary>
          <ul className="st-items">
            {done.map((item) => (
              <li key={item.id} className="st-item">
                <div className="st-item-main">
                  <span className="badge">{KIND_LABELS[item.kind]}</span>
                  <span className="st-item-title muted">{item.title}</span>
                </div>
                <div className="st-item-actions">
                  <button type="button" className="small-btn" onClick={() => void act(() => studyApi.updateItem(item.id, { done: false }))}>Reabrir</button>
                </div>
              </li>
            ))}
          </ul>
        </details>
      )}
    </div>
  )
}
