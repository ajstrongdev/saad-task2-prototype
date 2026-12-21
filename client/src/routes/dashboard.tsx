import { createFileRoute, redirect } from '@tanstack/react-router'
import { Button } from '@/components/ui/button'
import { currentUser } from '@/lib/api/auth'
import { LogOut } from 'lucide-react'

export const Route = createFileRoute('/dashboard')({
  beforeLoad: async () => {
    const user = await currentUser()
    if (!user) throw redirect({ to: '/' })
    return { user }
  },
  component: Dashboard,
})

function Dashboard() {
  const { user } = Route.useRouteContext()

  return (
    <main className="min-h-screen bg-muted/40">
      <div className="border-b bg-background">
        <div className="mx-auto flex max-w-6xl flex-col gap-4 px-6 py-5 sm:flex-row sm:items-center sm:justify-between">
          <div className="text-lg font-semibold">Attendance Monitoring System</div>
          <div className="flex items-center gap-2">
            <Button
              type="button"
              variant="ghost"
              aria-current="page"
              className="bg-primary/10 text-primary hover:bg-primary/15 hover:text-primary"
            >
              Home
            </Button>
            <Button type="button" variant="ghost">
              My Attendance
            </Button>
            <Button type="button" variant="ghost">
              <LogOut className="h-4 w-4" />
            </Button>
          </div>
        </div>
      </div>

      <div className="mx-auto max-w-6xl px-6 py-10">
        <div className="text-2xl font-semibold">Dashboard</div>
        <div className="mt-2 text-muted-foreground">Signed in as {user.email}</div>
      </div>
    </main>
  )
}
