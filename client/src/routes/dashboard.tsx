import { createFileRoute, redirect } from '@tanstack/react-router'
import { currentUser } from '@/lib/api/auth'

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
      <div className="mx-auto max-w-6xl px-6 py-10">
        <div className="text-2xl font-semibold">Dashboard</div>
        <div className="mt-2 text-muted-foreground">Signed in as {user.email}</div>
      </div>
    </main>
  )
}
