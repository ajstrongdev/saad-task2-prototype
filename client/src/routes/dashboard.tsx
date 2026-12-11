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
    <main className="mx-auto max-w-245 p-8">
      <h1 className="text-2xl font-semibold">Dashboard</h1>
      <p>Signed in as {user.email}</p>
    </main>
  )
}
