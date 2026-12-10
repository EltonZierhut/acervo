import { useEffect, useState } from 'react'
import type { FormEvent } from 'react'
import { studyApi } from '../api'
import { StudyNav } from '../components/StudyNav'
import type { Settings } from '../types'

// Configurações da rotina (spec 011, História 5).
export function SettingsPage() {
  const [settings, setSettings] = useState<Settings | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [saving, setSaving] = useState(false)
  const [saved, setSaved] = useState(false)

  useEffect(() => {
    studyApi.getSettings().then(setSettings).catch((err: Error) => setError(err.message))
  }, [])

  const change = <K extends keyof Settings>(key: K, value: Settings[K]) => {
    setSaved(false)
    setSettings((current) => current && { ...current, [key]: value })
  }

  const submit = async (event: FormEvent) => {
    event.preventDefault()
    if (!settings) return
    setSaving(true)
    setError(null)
    try {
      setSettings(await studyApi.updateSettings(settings))
      setSaved(true)
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Não foi possível salvar')
    } finally {
      setSaving(false)
    }
  }

  return (
    <section className="st-page">
      <header className="page-header">
        <h1>Estudos</h1>
      </header>
      <StudyNav />

      {!settings && !error && <p className="muted">Carregando…</p>}
      {error && <p className="error">{error}</p>}

      {settings && (
        <form className="form" onSubmit={submit}>
          <div className="row">
            <label>
              Duração da sessão (minutos)
              <input type="number" min={5} max={240} value={settings.daily_minutes}
                onChange={(e) => change('daily_minutes', Number(e.target.value))} />
            </label>
            <label>
              Meta semanal (sessões)
              <input type="number" min={1} max={7} value={settings.weekly_goal}
                onChange={(e) => change('weekly_goal', Number(e.target.value))} />
            </label>
          </div>
          <label>
            Folgas por mês
            <input type="number" min={0} max={10} value={settings.free_days_per_month}
              onChange={(e) => change('free_days_per_month', Number(e.target.value))} />
            <span className="muted small">Dia de folga não quebra a sequência.</span>
          </label>
          <label className="check st-check">
            <input type="checkbox" checked={settings.count_weekends}
              onChange={(e) => change('count_weekends', e.target.checked)} />
            Exigir estudo também no sábado e no domingo
          </label>
          <p className="muted small">
            Sem essa opção, fim de semana sem estudo não quebra a sequência, e estudar nele conta como dia a mais.
          </p>
          <div className="actions st-actions">
            <button type="submit" className="btn primary" disabled={saving}>{saving ? 'Salvando…' : 'Salvar'}</button>
            {saved && <span className="notice">Configurações salvas.</span>}
          </div>
        </form>
      )}
    </section>
  )
}
