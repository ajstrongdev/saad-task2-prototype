import { useState } from 'react'
import { useForm } from '@tanstack/react-form'
import { useMutation, useQueryClient } from '@tanstack/react-query'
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

type AuthMode = 'login' | 'register'

export function AuthCard(props: React.PropsWithChildren) {
  const [mode, setMode] = useState<AuthMode>('login')
  const [successMessage, setSuccessMessage] = useState('')
  const queryClient = useQueryClient()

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

      if (mode === 'register') {
        try {
          await registerMutation.mutateAsync({
            email: value.email,
            password: value.password,
          })
        } catch {
          return
        }
        const email = value.email
        form.reset()
        form.setFieldValue('email', email)
        setMode('login')
        setSuccessMessage('Account created. Log in to continue.')
        return
      }

      try {
        await loginMutation.mutateAsync({
          email: value.email,
          password: value.password,
        })
      } catch {
        return
      }
      setSuccessMessage('You are logged in.')
    },
  })

  const mutationError = registerMutation.error ?? loginMutation.error
  const isPending = registerMutation.isPending || loginMutation.isPending

  function changeMode(nextMode: AuthMode) {
    setMode(nextMode)
    setSuccessMessage('')
    registerMutation.reset()
    loginMutation.reset()
    form.reset()
  }

  return (
    <Card className="w-full max-w-sm">
      <CardHeader>
        <CardTitle>
          {mode === 'login' ? 'Login to your account' : 'Create an account'}
        </CardTitle>
        <CardDescription>
          {mode === 'login'
            ? 'Enter your email below to login to your account'
            : 'Enter your details below to create your account'}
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
                  if (mode === 'register' && value.length < 8) {
                    return 'Password must be at least 8 characters'
                  }
                  return undefined
                },
              }}
            >
              {(field) => (
                <div className="grid gap-2">
                  <div className="flex items-center">
                    <Label htmlFor={field.name}>Password</Label>
                    {mode === 'login' && (
                      <a
                        href="#"
                        className="ml-auto inline-block text-sm underline-offset-4 hover:underline"
                      >
                        Forgot your password?
                      </a>
                    )}
                  </div>
                  <Input
                    id={field.name}
                    name={field.name}
                    type="password"
                    autoComplete={
                      mode === 'login' ? 'current-password' : 'new-password'
                    }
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

            {mode === 'register' && (
              <form.Field
                name="confirmPassword"
                validators={{
                  onChangeListenTo: ['password'],
                  onChange: ({ value, fieldApi }) =>
                    value === fieldApi.form.getFieldValue('password')
                      ? undefined
                      : 'Passwords do not match',
                }}
              >
                {(field) => (
                  <div className="grid gap-2">
                    <Label htmlFor={field.name}>Confirm password</Label>
                    <Input
                      id={field.name}
                      name={field.name}
                      type="password"
                      autoComplete="new-password"
                      value={field.state.value}
                      onBlur={field.handleBlur}
                      onChange={(event) =>
                        field.handleChange(event.target.value)
                      }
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
            )}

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
                {isPending
                  ? 'Please wait...'
                  : mode === 'login'
                    ? 'Login'
                    : 'Create account'}
              </Button>
            )}
          </form.Subscribe>
          <Button
            type="button"
            variant="outline"
            className="w-full"
            onClick={() => changeMode(mode === 'login' ? 'register' : 'login')}
          >
            {mode === 'login' ? 'Sign Up' : 'Back to Login'}
          </Button>
        </CardFooter>
      </form>
      {props.children}
    </Card>
  )
}
