import { useState } from 'react'
import { useAsync, useDebounce } from '../../../core/hooks'
import { studyApi } from '../api'
import { RatingPicker } from '../components/RatingPicker'
import { StudyNav } from '../components/StudyNav'
import { formatDay, formatMinutes, sessionStatusLabel } from '../labels'
import type { Session } from '../types'

// Histórico das sessões, com busca nos aprendizados (spec 011, História 4).
export function HistoryPage() {
  const [query, setQuery] = useState('')
  const [page, setPage] = useState(1)
  const q = useDebounce(query)
  const sessions = useAsync(() => studyApi.listSessions({ q, page }), [q, page])
  const meta = sessions.data?.meta

  return (
    <section className="st-page">
      <header className="page-header">
        <h1>Estudos</h1>
        {meta && <span className="muted small">{meta.total} {meta.total === 1 ? 'sessão' : 'sessões'}</span>}
      </header>
      <StudyNav />

      <div className="filters">
        <input className="search" type="search" value={query} placeholder="Buscar nos aprendizados, temas e materiais"
          aria-label="Buscar no histórico" onChange={(e) => {
            setQuery(e.target.value)
            setPage(1)
          }} />
      </div>

      {sessions.error && <p className="error">{sessions.error}</p>}
      {sessions.loading && !sessions.data && <p className="muted">Carregando…</p>}
      {sessions.data && sessions.data.data.length === 0 && (
        <div className="empty">{q ? 'Nada encontrado.' : 'Nenhuma sessão ainda. A primeira começa na tela Hoje.'}</div>
      )}

      <ul className="card-list">
        {sessions.data?.data.map((session) => <SessionCard key={session.id} session={session} onChanged={sessions.reload} />)}
      </ul>

      {meta && meta.total_pages > 1 && (
        <div className="pagination">
          <button type="button" disabled={page <= 1} onClick={() => setPage(page - 1)}>Anterior</button>
          <span className="muted small">Página {meta.page} de {meta.total_pages}</span>
          <button type="button" disabled={page >= meta.total_pages} onClick={() => setPage(page + 1)}>Próxima</button>
        </div>
      )}
    </section>
  )
}

function SessionCard({ session, onChanged }: { session: Session; onChanged: () => void }) {
  const [editing, setEditing] = useState(false)
  const [learning, setLearning] = useState(session.learning ?? '')
  const [rating, setRating] = useState<number | null>(session.rating)
  const [error, setError] = useState<string | null>(null)

  const save = async () => {
    setError(null)
    try {
      await studyApi.updateSession(session.id, { learning, rating })
      setEditing(false)
      onChanged()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Não foi possível salvar')
    }
  }

  const remove = async () => {
    if (!window.confirm(`Apagar a sessão de ${formatDay(session.study_date, { day: '2-digit', month: '2-digit', year: 'numeric' })}?`)) return
    try {
      await studyApi.deleteSession(session.id)
      onChanged()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Não foi possível apagar')
    }
  }

  return (
    <li className={`card st-session st-session-${session.status}`}>
      <div className="meta">
        <strong>{formatDay(session.study_date, { weekday: 'short', day: '2-digit', month: '2-digit', year: 'numeric' })}</strong>
        <span className={`st-status st-status-${session.status}`}>{sessionStatusLabel(session)}</span>
        {session.status !== 'skipped' && <span className="muted small">{formatMinutes(session.elapsed_seconds)}</span>}
        {session.rating && <span className="muted small">Nota {session.rating}/5</span>}
      </div>
      {session.topic_name && (
        <p className="st-session-topic">
          {session.topic_name}
          {session.item_title && <span className="muted"> · {session.item_title}</span>}
        </p>
      )}

      {editing ? (
        <div className="form st-edit">
          <label>
            Aprendizado
            <textarea value={learning} onChange={(e) => setLearning(e.target.value)} rows={3} maxLength={1000} />
          </label>
          <RatingPicker value={rating} onChange={setRating} />
          <div className="actions st-actions">
            <button type="button" className="btn primary" onClick={() => void save()} disabled={!learning.trim()}>Salvar</button>
            <button type="button" className="btn" onClick={() => setEditing(false)}>Cancelar</button>
          </div>
        </div>
      ) : (
        session.learning && <blockquote className="st-learning">{session.learning}</blockquote>
      )}

      {error && <p className="error">{error}</p>}
      {!editing && (
        <div className="st-item-actions">
          {session.status === 'done' && <button type="button" className="small-btn" onClick={() => setEditing(true)}>Editar</button>}
          <button type="button" className="small-btn danger" onClick={() => void remove()}>Apagar</button>
        </div>
      )}
    </li>
  )
}
