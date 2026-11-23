import { createFileRoute } from '@tanstack/react-router'
import { AuthCard } from "@/components/auth.tsx"

export const Route = createFileRoute('/')({ component: Home })

function Home() {
  return (
    <div className="p-8 mx-auto flex min-h-screen w-full max-w-[980px] flex-col items-center justify-center gap-8 ">
      <AuthCard />
    </div>
  )
}
