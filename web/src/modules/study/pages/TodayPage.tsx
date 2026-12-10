import { useCallback, useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { studyApi } from '../api'
import { FinishForm } from '../components/FinishForm'
import { ItemDetails } from '../components/ItemDetails'
import { ProgressSummary } from '../components/ProgressSummary'
import { StudyNav } from '../components/StudyNav'
import { UpcomingItems } from '../components/UpcomingItems'
import { useWakeLock } from '../components/useWakeLock'
import { formatClock, formatDay, formatMinutes, plural, secondsStudied } from '../labels'
import type { FinishInput, Item, Session, Today, Topic } from '../types'

// Tela inicial do módulo: a sessão do dia pronta, o timer e o fechamento (spec 011, História 1).
export function TodayPage() {
  const [today, setToday] = useState<Today | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)

  const load = useCallback(() => {
    studyApi.today()
      .then((data) => {
        setError(null)
        setToday(data)
      })
      .catch((err: Error) => setError(err.message))
  }, [])

  useEffect(() => load(), [load])

  // Roda uma ação e recarrega o dia; erros aparecem no topo.
  const run = async (action: () => Promise<unknown>) => {
    setBusy(true)
    setError(null)
    try {
      await action()
      load()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Algo deu errado')
    } finally {
      setBusy(false)
    }
  }

  return (
    <section className="st-page">
      <header className="page-header">
        <h1>Estudos</h1>
        {today && <span className="muted small">{formatDay(today.study_date, { weekday: 'long', day: 'numeric', month: 'long' })}</span>}
      </header>
      <StudyNav />

      {error && <p className="error">{error}</p>}
      {!today && !error && <p className="muted">Carregando…</p>}

      {today && (
        <>
          <ProgressSummary progress={today.progress} />
          <TodayBody today={today} busy={busy} run={run} onChange={load} />
        </>
      )}
    </section>
  )
}

interface BodyProps {
  today: Today
  busy: boolean
  run: (action: () => Promise<unknown>) => Promise<void>
  onChange: () => void
}

function TodayBody({ today, busy, run, onChange }: BodyProps) {
  const { session, settings } = today

  if (session?.status === 'in_progress') {
    return <RunningSession key={session.updated_at} session={session} upcoming={today.upcoming} dailyMinutes={settings.daily_minutes}
      onChange={onChange} />
  }
  if (session?.status === 'done') return <DoneSession session={session} />

  if (today.topics_count === 0) {
    return (
      <div className="empty st-empty">
        <p><strong>Monte sua trilha para começar.</strong></p>
        <p>A trilha diz o que estudar em cada dia da semana. Comece pela trilha pronta e ajuste depois.</p>
        <div className="st-actions st-center">
          <button type="button" className="btn primary" disabled={busy} onClick={() => void run(() => studyApi.createDefaultTrack())}>
            Usar trilha rumo a staff
          </button>
          <Link to="/estudos/trilha" className="btn">Montar a minha</Link>
        </div>
      </div>
    )
  }

  return (
    <>
      {session?.status === 'skipped' && (
        <p className="notice st-notice">
          {session.free_day ? 'Hoje está marcado como folga: a sequência não quebra.' : 'Você pulou hoje.'} Se der tempo, ainda dá
          para estudar.
        </p>
      )}
      <SuggestionCard today={today} busy={busy} run={run} />
      {!session && (
        <div className="st-skip">
          <button type="button" className="btn" disabled={busy || today.progress.free_days_left === 0}
            onClick={() => void run(() => studyApi.skip(true))}>
            Usar folga hoje
          </button>
          <button type="button" className="link-button small" disabled={busy}
            onClick={() => {
              if (window.confirm('Pular hoje sem usar folga? Num dia exigido, a sequência quebra.')) void run(() => studyApi.skip(false))
            }}>
            Pular sem folga
          </button>
        </div>
      )}
    </>
  )
}

// Sugestão do dia, com a opção de trocar de tema.
function SuggestionCard({ today, busy, run }: Omit<BodyProps, 'onChange'>) {
  const suggestion = today.suggestion
  const [choosing, setChoosing] = useState(!suggestion)
  const [topics, setTopics] = useState<Topic[] | null>(null)
  const minutes = today.settings.daily_minutes

  useEffect(() => {
    if (!choosing || topics) return
    let active = true
    studyApi.listTopics().then((list) => active && setTopics(list)).catch(() => active && setTopics([]))
    return () => {
      active = false
    }
  }, [choosing, topics])

  return (
    <article className="card st-today">
      {suggestion ? (
        <>
          <span className="muted small">Tema de hoje</span>
          <h2>{suggestion.topic.name}</h2>
          {suggestion.topic.focus && <p className="description">{suggestion.topic.focus}</p>}
          {suggestion.item ? (
            <ItemDetails item={suggestion.item} />
          ) : (
            <p className="muted">
              Nenhum material na fila deste tema: estudo livre. <Link to="/estudos/trilha">Adicionar material</Link>
            </p>
          )}
          <button type="button" className="btn primary st-start" disabled={busy}
            onClick={() => void run(() => studyApi.start(suggestion.topic.id, suggestion.item?.id))}>
            Começar {minutes} min
          </button>
          <UpcomingItems items={today.upcoming} />
          {!choosing && (
            <button type="button" className="link-button small st-other" onClick={() => setChoosing(true)}>Estudar outro tema</button>
          )}
        </>
      ) : (
        <>
          <h2>Nenhum tema para hoje</h2>
          <p className="muted">A trilha não tem tema neste dia da semana. Escolha um para estudar mesmo assim.</p>
        </>
      )}

      {choosing && <TopicChooser topics={topics} busy={busy} excludeId={suggestion?.topic.id}
        onPick={(topic) => void run(() => studyApi.start(topic.id))} />}
    </article>
  )
}

interface ChooserProps {
  topics: Topic[] | null
  busy: boolean
  excludeId?: number
  onPick: (topic: Topic) => void
}

function TopicChooser({ topics, busy, excludeId, onPick }: ChooserProps) {
  if (!topics) return <p className="muted small">Carregando temas…</p>

  const options = topics.filter((topic) => topic.id !== excludeId)
  if (options.length === 0) return <p className="muted small">Não há outros temas na trilha.</p>

  return (
    <div className="st-chooser">
      <span className="muted small">{excludeId ? 'Ou comece com outro tema:' : 'Escolha o tema:'}</span>
      <ul className="st-choices">
        {options.map((topic) => (
          <li key={topic.id}>
            <button type="button" className="btn st-choice" disabled={busy} onClick={() => onPick(topic)}>
              <span>{topic.name}</span>
              <span className="muted small">{plural(topic.pending_items, 'material', 'materiais')}</span>
            </button>
          </li>
        ))}
      </ul>
    </div>
  )
}

// Sessão em andamento: timer guardado no servidor, pausa e fechamento.
interface RunningProps {
  session: Session
  upcoming: Item[]
  dailyMinutes: number
  onChange: () => void
}

function RunningSession({ session: initial, upcoming, dailyMinutes, onChange }: RunningProps) {
  const [session, setSession] = useState(initial)
  const [now, setNow] = useState(() => Date.now())
  const [finishing, setFinishing] = useState(false)
  const [choosingItem, setChoosingItem] = useState(false)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const running = Boolean(session.running_since)

  useEffect(() => {
    if (!running) return
    const timer = setInterval(() => setNow(Date.now()), 1000)
    return () => clearInterval(timer)
  }, [running])

  useWakeLock(running && !finishing)

  const studied = secondsStudied(session, now)
  const remaining = dailyMinutes * 60 - studied
  const percent = Math.min(100, Math.round((studied / (dailyMinutes * 60)) * 100))

  const toggle = async () => {
    setBusy(true)
    setError(null)
    try {
      setSession(await (running ? studyApi.pause(session.id) : studyApi.resume(session.id)))
      setNow(Date.now())
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Não foi possível atualizar o timer')
    } finally {
      setBusy(false)
    }
  }

  const changeItem = async (item: Item) => {
    setBusy(true)
    setError(null)
    try {
      await studyApi.changeItem(session.id, item.id)
      onChange()
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Não foi possível trocar o material')
      setBusy(false)
    }
  }

  const itemMissing = !session.item && Boolean(session.item_title)

  const finish = async (input: FinishInput) => {
    await studyApi.finish(session.id, input)
    onChange()
  }

  return (
    <article className="card st-today">
      <span className="muted small">Estudando</span>
      <h2>{session.topic_name}</h2>
      {session.item && !finishing ? <ItemDetails item={session.item} /> : session.item_title && <p className="st-item-title">{session.item_title}</p>}
      {itemMissing && !finishing && (
        <p className="notice">Este material foi removido da fila. {upcoming.length > 0 ? 'Escolha outro abaixo para ver link, exercício e pergunta.' : ''}</p>
      )}
      {!finishing && session.topic_id && (upcoming.length > 0) && (
        choosingItem || itemMissing ? (
          <div className="st-chooser">
            <span className="muted small">{session.item_id ? 'Trocar por:' : 'Estudar com:'}</span>
            <ul className="st-choices">
              {upcoming.map((item) => (
                <li key={item.id}>
                  <button type="button" className="btn st-choice" disabled={busy} onClick={() => void changeItem(item)}>
                    <span>{item.title}</span>
                  </button>
                </li>
              ))}
            </ul>
            {!itemMissing && <button type="button" className="link-button small st-other" onClick={() => setChoosingItem(false)}>Cancelar</button>}
          </div>
        ) : (
          <button type="button" className="link-button small st-other" onClick={() => setChoosingItem(true)}>Trocar material</button>
        )
      )}

      {!finishing ? (
        <>
          <div className={`st-timer${remaining < 0 ? ' over' : ''}`} role="timer" aria-live="off">
            <span className="st-clock">{remaining >= 0 ? formatClock(remaining) : `+${formatClock(-remaining)}`}</span>
            <span className="muted small">
              {remaining >= 0 ? `restantes de ${dailyMinutes} min` : `além dos ${dailyMinutes} min`}
              {!running && ' · pausado'}
            </span>
            <span className="progress-track" aria-hidden><span className="progress-fill" style={{ width: `${percent}%` }} /></span>
          </div>
          {error && <p className="error">{error}</p>}
          <div className="st-actions">
            <button type="button" className="btn" disabled={busy} onClick={() => void toggle()}>{running ? 'Pausar' : 'Retomar'}</button>
            <button type="button" className="btn primary" onClick={() => setFinishing(true)}>Encerrar</button>
          </div>
          {!choosingItem && !itemMissing && <UpcomingItems items={upcoming} />}
        </>
      ) : (
        <>
          <p className="muted small">Tempo estudado: {formatMinutes(studied)}</p>
          <FinishForm hasItem={Boolean(session.item)} closingQuestion={session.item?.closing_question ?? null}
            onSubmit={finish} onCancel={() => setFinishing(false)} />
        </>
      )}
    </article>
  )
}

function DoneSession({ session }: { session: Session }) {
  return (
    <article className="card st-today st-done">
      <span className="muted small">Sessão de hoje concluída</span>
      <h2>{session.topic_name}</h2>
      {session.item_title && <p className="muted">{session.item_title}</p>}
      <blockquote className="st-learning">{session.learning}</blockquote>
      <div className="meta">
        <span>{formatMinutes(session.elapsed_seconds)}</span>
        {session.rating && <span>Nota {session.rating}/5</span>}
        {!session.counts && <span className="muted">abaixo do mínimo para a sequência</span>}
      </div>
      <p className="small"><Link to="/estudos/historico">Ver o histórico</Link> · <Link to="/estudos/trilha">Ajustar a trilha</Link></p>
    </article>
  )
}
