import { useState } from 'react'
import { useForm } from '@tanstack/react-form'
import { useMutation, useQueryClient } from '@tanstack/react-query'
import { useNavigate } from '@tanstack/react-router'
import { Button } from '@/components/ui/button'
import {
  Card,
  CardContent,
  CardDescription,
  CardFooter,
  CardHeader,
  CardTitle,
} from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { login, register } from '@/lib/api/auth.ts'

export function AuthCard(props: React.PropsWithChildren) {
  const [successMessage, setSuccessMessage] = useState('')
  const queryClient = useQueryClient()
  const navigate = useNavigate()

  const registerMutation = useMutation({ mutationFn: register })
  const loginMutation = useMutation({
    mutationFn: login,
    onSuccess: (user) => queryClient.setQueryData(['auth', 'me'], user),
  })

  const form = useForm({
    defaultValues: {
      email: '',
      password: '',
      confirmPassword: '',
    },
    onSubmit: async ({ value }) => {
      setSuccessMessage('')
      registerMutation.reset()
      loginMutation.reset()

      try {
        await loginMutation.mutateAsync({
          email: value.email,
          password: value.password,
        })
      } catch {
        return
      }
      setSuccessMessage('You are logged in.')
      await navigate({ to: '/dashboard' })
    },
  })

  const mutationError = registerMutation.error ?? loginMutation.error
  const isPending = registerMutation.isPending || loginMutation.isPending

  return (
    <Card className="w-full max-w-sm">
      <CardHeader>
        <CardTitle>
          Sign in to your account
        </CardTitle>
        <CardDescription>
          Enter your email and password to access your account.
        </CardDescription>
      </CardHeader>
      <form
        onSubmit={(event) => {
          event.preventDefault()
          event.stopPropagation()
          void form.handleSubmit()
        }}
      >
        <CardContent>
          <div className="flex flex-col gap-6">
            <form.Field
              name="email"
              validators={{
                onBlur: ({ value }) => {
                  if (!value.trim()) return 'Email is required'
                  if (!/^\S+@\S+\.\S+$/.test(value))
                    return 'Enter a valid email'
                  return undefined
                },
              }}
            >
              {(field) => (
                <div className="grid gap-2">
                  <Label htmlFor={field.name}>Email</Label>
                  <Input
                    id={field.name}
                    name={field.name}
                    type="email"
                    placeholder="you@example.com"
                    autoComplete="email"
                    value={field.state.value}
                    onBlur={field.handleBlur}
                    onChange={(event) => field.handleChange(event.target.value)}
                    aria-invalid={field.state.meta.errors.length > 0}
                  />
                  {field.state.meta.errors.map((error) => (
                    <p key={error} className="text-sm text-destructive">
                      {error}
                    </p>
                  ))}
                </div>
              )}
            </form.Field>

            <form.Field
              name="password"
              validators={{
                onBlur: ({ value }) => {
                  if (!value) return 'Password is required'
                  return undefined
                },
              }}
            >
              {(field) => (
                <div className="grid gap-2">
                  <div className="flex items-center">
                    <Label htmlFor={field.name}>Password</Label>
                  </div>
                  <Input
                    id={field.name}
                    name={field.name}
                    type="password"
                    value={field.state.value}
                    onBlur={field.handleBlur}
                    onChange={(event) => field.handleChange(event.target.value)}
                    aria-invalid={field.state.meta.errors.length > 0}
                  />
                  {field.state.meta.errors.map((error) => (
                    <p key={error} className="text-sm text-destructive">
                      {error}
                    </p>
                  ))}
                </div>
              )}
            </form.Field>
            <div aria-live="polite">
              {mutationError && (
                <p className="text-sm text-destructive">
                  {mutationError.message}
                </p>
              )}
              {successMessage && (
                <p className="text-sm text-emerald-600">{successMessage}</p>
              )}
            </div>
          </div>
        </CardContent>
        <CardFooter className="mt-6 flex-col gap-2">
          <form.Subscribe selector={(state) => [state.canSubmit]}>
            {([canSubmit]) => (
              <Button
                type="submit"
                className="w-full"
                disabled={!canSubmit || isPending}
              >
                {isPending ? 'Signing in...' : 'Sign In'}
              </Button>
            )}
          </form.Subscribe>
        </CardFooter>
      </form>
      {props.children}
    </Card>
  )
}
