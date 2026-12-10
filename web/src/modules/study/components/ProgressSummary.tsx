import { plural } from '../labels'
import type { Progress } from '../types'

// Sequência, meta da semana e folgas do mês, no topo da tela Hoje.
export function ProgressSummary({ progress }: { progress: Progress }) {
  const weekPercent = Math.min(100, Math.round((progress.week_done / progress.week_goal) * 100))
  return (
    <div className="st-progress" aria-label="Progresso">
      <div className="card st-stat">
        <span className="st-stat-value">{progress.streak}</span>
        <span className="muted small">{progress.streak === 1 ? 'dia seguido' : 'dias seguidos'}</span>
      </div>
      <div className="card st-stat">
        <span className="st-stat-value">{progress.week_done}/{progress.week_goal}</span>
        <span className="muted small">na semana</span>
        <span className="progress-track" aria-hidden><span className="progress-fill" style={{ width: `${weekPercent}%` }} /></span>
      </div>
      <div className="card st-stat">
        <span className="st-stat-value">{progress.free_days_left}</span>
        <span className="muted small">{progress.free_days_left === 1 ? 'folga no mês' : 'folgas no mês'}</span>
      </div>
      <p className="muted small st-progress-hint">
        Conta o dia com pelo menos {plural(progress.min_minutes, 'minuto', 'minutos')} de estudo.
      </p>
    </div>
  )
}
