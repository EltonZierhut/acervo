import { BookIcon } from '../../core/icons'
import type { OrganizerModule } from '../types'
import { HistoryPage } from './pages/HistoryPage'
import { SettingsPage } from './pages/SettingsPage'
import { TodayPage } from './pages/TodayPage'
import { TrackPage } from './pages/TrackPage'

export const studyModule: OrganizerModule = {
  key: 'study',
  name: 'Estudos',
  icon: <BookIcon />,
  path: '/estudos',
  routes: [
    { index: true, element: <TodayPage /> },
    { path: 'trilha', element: <TrackPage /> },
    { path: 'historico', element: <HistoryPage /> },
    { path: 'configuracoes', element: <SettingsPage /> },
  ],
}
