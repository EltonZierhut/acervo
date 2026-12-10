interface Props {
  value: number | null
  onChange: (value: number | null) => void
}

// Nota de 1 a 5 da sessão em botões grandes; tocar na nota escolhida de novo limpa.
export function RatingPicker({ value, onChange }: Props) {
  return (
    <div className="st-rating" role="radiogroup" aria-label="Nota da sessão">
      {[1, 2, 3, 4, 5].map((score) => (
        <button key={score} type="button" role="radio" aria-checked={value === score}
          className={`st-rating-btn${value === score ? ' active' : ''}`}
          onClick={() => onChange(value === score ? null : score)}>
          {score}
        </button>
      ))}
    </div>
  )
}
