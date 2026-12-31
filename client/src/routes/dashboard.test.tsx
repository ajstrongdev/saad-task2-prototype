import { createMemoryHistory, RouterProvider } from "@tanstack/react-router";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, expect, it, vi } from "vitest";
import { getRouter } from "@/router";

vi.mock("@tanstack/react-devtools", () => ({ TanStackDevtools: () => null }));

afterEach(() => {
  cleanup();
  vi.unstubAllGlobals();
});

function renderDashboard() {
  window.scrollTo = vi.fn();
  const router = getRouter();
  router.update({
    history: createMemoryHistory({ initialEntries: ["/dashboard"] }),
  });
  render(
    <QueryClientProvider client={new QueryClient()}>
      <RouterProvider router={router} />
    </QueryClientProvider>,
  );
}

it("shows the dashboard for a valid backend session", async () => {
  const fetchMock = vi.fn().mockResolvedValue({
    ok: true,
    status: 200,
    json: async () => ({ id: 1, email: "student@example.com" }),
  });
  vi.stubGlobal("fetch", fetchMock);

  renderDashboard();

  expect(await screen.findByText("Signed in as student@example.com")).toBeInTheDocument();
  expect(fetchMock).toHaveBeenCalledWith(expect.stringMatching(/\/auth\/me$/), {
    credentials: "include",
  });
});

it("redirects to sign in when the backend rejects the session", async () => {
  vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ status: 401 }));

  renderDashboard();

  expect(await screen.findByText("Sign in to your account")).toBeInTheDocument();
  expect(screen.queryByText("Dashboard")).not.toBeInTheDocument();
});
