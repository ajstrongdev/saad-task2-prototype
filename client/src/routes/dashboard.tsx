import { createFileRoute, redirect } from "@tanstack/react-router";
import { currentUser } from "@/lib/api/auth";
import Navbar from "@/components/navbar";

export const Route = createFileRoute("/dashboard")({
  beforeLoad: async () => {
    const user = await currentUser();
    if (!user) throw redirect({ to: "/" });
    return { user };
  },
  component: Dashboard,
});

function Dashboard() {
  const { user } = Route.useRouteContext();
  const [firstName, lastName] = user.email
    .split("@")[0]
    .split("_")
    .map((name) => name.charAt(0).toUpperCase() + name.slice(1));
  const today = new Date();
  const day = today.getDate();
  const ordinal = day % 100 >= 11 && day % 100 <= 13
    ? "th"
    : ["th", "st", "nd", "rd"][day % 10] ?? "th";
  const weekday = today.toLocaleDateString("en-GB", { weekday: "long" });
  const month = today.toLocaleDateString("en-GB", { month: "long" });
  const dateLabel = `${weekday.charAt(0).toUpperCase()}${weekday.slice(1)} ${day}${ordinal} ${month.charAt(0).toUpperCase()}${month.slice(1)} ${today.getFullYear()}`;

  return (
    <main className="min-h-screen bg-muted/40">
      <Navbar currentPage="home" />

      <div className="mx-auto max-w-6xl px-6 py-10">
        <div className="text-2xl font-semibold">Welcome, {firstName} {lastName}</div>
        <div className="mt-2 text-muted-foreground">{dateLabel}</div>
      </div>
    </main>
  );
}
