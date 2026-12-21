import { Button } from '@/components/ui/button'
import { useRouterState } from '@tanstack/react-router'
import { LogOut } from 'lucide-react'

export function Navbar() {
  const pathname = useRouterState({ select: (state) => state.location.pathname }) 
  const currentPage =
    pathname === '/dashboard'
      ? 'home'
      : pathname.startsWith('/dashboard/attendance')
        ? 'attendance'
        : undefined

  return (
    <div className="border-b bg-background">
      <div className="mx-auto flex max-w-6xl flex-col gap-4 px-6 py-5 sm:flex-row sm:items-center sm:justify-between">
        <div className="text-lg font-semibold">Attendance Monitoring System</div>
        <div className="flex items-center gap-2">
          <Button
            type="button"
            variant="ghost"
            aria-current={currentPage === 'home' ? 'page' : undefined}
            className={
              currentPage === 'home'
                ? 'bg-primary/10 text-primary hover:bg-primary/15 hover:text-primary'
                : undefined
            }
          >
            Home
          </Button>
          <Button
            type="button"
            variant="ghost"
            aria-current={currentPage === 'attendance' ? 'page' : undefined}
            className={
              currentPage === 'attendance'
                ? 'bg-primary/10 text-primary hover:bg-primary/15 hover:text-primary'
                : undefined
            }
          >
            My Attendance
          </Button>
          <Button type="button" variant="ghost" aria-label="Sign out">
            <LogOut className="h-4 w-4" />
          </Button>
        </div>
      </div>
    </div>
  )
}
