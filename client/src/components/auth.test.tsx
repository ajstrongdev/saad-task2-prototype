import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { cleanup, render, screen } from '@testing-library/react'
import userEvent from '@testing-library/user-event'
import { afterEach, describe, expect, it, vi } from 'vitest'
import { AuthCard } from '@/components/auth'

function renderAuthCard() {
  const queryClient = new QueryClient({
    defaultOptions: {
      mutations: { retry: false },
    },
  })

  return render(
    <QueryClientProvider client={queryClient}>
      <AuthCard />
    </QueryClientProvider>,
  )
}

function jsonResponse(body: unknown, ok = true) {
  return {
    ok,
    headers: new Headers({ 'content-type': 'application/json' }),
    json: async () => body,
    text: async () => JSON.stringify(body),
  } as Response
}

async function completeRegistrationForm() {
  const user = userEvent.setup()
  await user.click(screen.getByRole('button', { name: 'Sign Up' }))
  await user.type(screen.getByLabelText('Email'), 'student@example.com')
  await user.type(screen.getByLabelText('Password'), 'password123')
  await user.type(screen.getByLabelText('Confirm password'), 'password123')
  await user.click(screen.getByRole('button', { name: 'Create account' }))
}

afterEach(() => {
  cleanup()
  vi.unstubAllGlobals()
})

describe('AuthCard registration', () => {
  it('registers an account and returns to login mode', async () => {
    const fetchMock = vi
      .fn()
      .mockResolvedValue(jsonResponse({ id: 1, email: 'student@example.com' }))
    vi.stubGlobal('fetch', fetchMock)
    renderAuthCard()

    await completeRegistrationForm()

    expect(
      await screen.findByText('Account created. Log in to continue.'),
    ).toBeInTheDocument()
    expect(screen.getByRole('button', { name: 'Login' })).toBeInTheDocument()
    expect(fetchMock).toHaveBeenCalledWith(
      expect.stringMatching(/\/auth\/register$/),
      expect.objectContaining({
        method: 'POST',
        credentials: 'include',
        body: JSON.stringify({
          email: 'student@example.com',
          password: 'password123',
        }),
      }),
    )
  })

  it('shows registration errors returned by the backend', async () => {
    vi.stubGlobal(
      'fetch',
      vi
        .fn()
        .mockResolvedValue(
          jsonResponse(
            { error: 'An account with this email already exists' },
            false,
          ),
        ),
    )
    renderAuthCard()

    await completeRegistrationForm()

    expect(
      await screen.findByText('An account with this email already exists'),
    ).toBeInTheDocument()
    expect(
      screen.getByRole('button', { name: 'Create account' }),
    ).toBeInTheDocument()
  })
})
