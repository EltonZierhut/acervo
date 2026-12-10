import { NavLink } from 'react-router-dom'

const LINKS = [
  { to: '/estudos', label: 'Hoje', end: true },
  { to: '/estudos/trilha', label: 'Trilha', end: false },
  { to: '/estudos/historico', label: 'Histórico', end: false },
  { to: '/estudos/configuracoes', label: 'Ajustes', end: false },
]

// Navegação entre as telas do módulo, no topo de cada uma.
export function StudyNav() {
  return (
    <nav className="tabs st-tabs" aria-label="Telas de Estudos">
      {LINKS.map((link) => (
        <NavLink key={link.to} to={link.to} end={link.end} className={({ isActive }) => `tab${isActive ? ' active' : ''}`}>
          {link.label}
        </NavLink>
      ))}
    </nav>
  )
}
