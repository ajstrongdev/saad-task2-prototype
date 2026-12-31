import { API_URL } from "@/lib/types";
import type { User } from "@/lib/types";

type Credentials = {
  email: string;
  password: string;
};

async function authRequest(path: string, credentials: Credentials) {
  const response = await fetch(`${API_URL}${path}`, {
    method: "POST",
    credentials: "include",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify(credentials),
  });

  const contentType = response.headers.get("content-type");
  const body = contentType?.includes("application/json")
    ? ((await response.json()) as User | { error?: string })
    : await response.text();

  if (!response.ok) {
    const message =
      typeof body === "string" ? body : (body.error ?? "Unable to complete the request");
    throw new Error(message);
  }

  return body as User;
}

export function register(credentials: Credentials) {
  return authRequest("/auth/register", credentials);
}

export function login(credentials: Credentials) {
  return authRequest("/auth/login", credentials);
}

export async function currentUser(): Promise<User | null> {
  const response = await fetch(`${API_URL}/auth/me`, {
    credentials: "include",
  });

  if (response.status === 401) return null;
  if (!response.ok) throw new Error("Unable to check your session");

  return (await response.json()) as User;
}
