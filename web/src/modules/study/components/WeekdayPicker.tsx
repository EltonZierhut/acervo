import { WEEKDAYS } from '../labels'

interface Props {
  value: number[]
  onChange: (value: number[]) => void
}

// Dias da semana como botões de alternar (toque), de segunda a domingo.
export function WeekdayPicker({ value, onChange }: Props) {
  const toggle = (day: number) =>
    onChange(value.includes(day) ? value.filter((d) => d !== day) : [...value, day].sort((a, b) => a - b))

  return (
    <div className="st-weekdays" role="group" aria-label="Dias da semana">
      {WEEKDAYS.map((day) => (
        <button key={day.value} type="button" aria-pressed={value.includes(day.value)} title={day.long}
          className={`st-weekday${value.includes(day.value) ? ' active' : ''}`} onClick={() => toggle(day.value)}>
          {day.short}
        </button>
      ))}
    </div>
  )
}
