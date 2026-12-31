import { createFileRoute, redirect } from "@tanstack/react-router";
import { currentUser } from "@/lib/api/auth";
import Navbar from "@/components/navbar";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { ChevronLeft, ChevronRight } from "lucide-react";
import { useEffect, useState } from "react";
import { API_URL, type AttendanceRecord, type ClassRecord } from "@/lib/types";

export const Route = createFileRoute("/dashboard")({
  beforeLoad: async () => {
    const user = await currentUser();
    if (!user) throw redirect({ to: "/" });
    return { user };
  },
  component: Dashboard,
});

function Dashboard() {
  const pageSize = 10;
  const { user } = Route.useRouteContext();
  const [records, setRecords] = useState<AttendanceRecord[]>([]);
  const [page, setPage] = useState(0);
  const [loadError, setLoadError] = useState(false);
  const [nextClass, setNextClass] = useState<ClassRecord | null>();
  const [nextClassError, setNextClassError] = useState(false);
  useEffect(() => {
    fetch(`${API_URL}/attendance`, { credentials: "include" })
      .then((response) => {
        if (!response.ok) throw new Error("Unable to load attendance");
        return response.json() as Promise<AttendanceRecord[]>;
      })
      .then(setRecords)
      .catch(() => setLoadError(true));
    fetch(`${API_URL}/attendance/next`, { credentials: "include" })
      .then((response) => {
        if (!response.ok) throw new Error("Unable to load next class");
        return response.json() as Promise<ClassRecord[]>;
      })
      .then((classes) => setNextClass(classes[0] ?? null))
      .catch(() => setNextClassError(true));
  }, []);
  const [firstName, lastName] = user.email
    .split("@")[0]
    .split("_")
    .map((name) => name.charAt(0).toUpperCase() + name.slice(1));
  const attended = records.filter((record) => record.present).length;
  const attendancePercent = records.length === 0
    ? 0
    : Math.round((attended / records.length) * 100);
  const today = new Date();
  const day = today.getDate();
  const ordinal = day % 100 >= 11 && day % 100 <= 13
    ? "th"
    : ["th", "st", "nd", "rd"][day % 10] ?? "th";
  const weekday = today.toLocaleDateString("en-GB", { weekday: "long" });
  const month = today.toLocaleDateString("en-GB", { month: "long" });
  const dateLabel = `${weekday.charAt(0).toUpperCase()}${weekday.slice(1)} ${day}${ordinal} ${month.charAt(0).toUpperCase()}${month.slice(1)} ${today.getFullYear()}`;
  const pageCount = Math.ceil(records.length / pageSize);
  const pageRecords = records.slice(page * pageSize, (page + 1) * pageSize);

  return (
    <main className="min-h-screen bg-muted/40">
      <Navbar currentPage="home" />

      <div className="mx-auto max-w-6xl px-6 py-10">
        <section className="mb-8">
          <h1 className="text-3xl font-semibold">Welcome, {firstName} {lastName}</h1>
          <p className="mt-2 text-muted-foreground">{dateLabel}</p>
        </section>
        <section className="mb-8 grid gap-4 sm:grid-cols-2">
          <Card>
            <CardHeader>
              <CardDescription>Overall attendance</CardDescription>
              <CardTitle className="text-4xl text-primary">{attendancePercent}%</CardTitle>
            </CardHeader>
            <CardContent className="text-muted-foreground">
              Across {records.length} recorded classes
            </CardContent>
          </Card>
          <Card>
            <CardHeader>
              <CardTitle>Next class</CardTitle>
            </CardHeader>
            <CardContent>
              {nextClassError ? (
                <CardDescription>Could not load your next class.</CardDescription>
              ) : nextClass === undefined ? (
                <CardDescription>Loading…</CardDescription>
              ) : nextClass === null ? (
                <CardDescription>No upcoming classes</CardDescription>
              ) : (
                <>
                  <p className="font-medium">{nextClass.module} · {nextClass.classType}</p>
                  <CardDescription>
                    {nextClass.startTime}–{nextClass.endTime}
                  </CardDescription>
                </>
              )}
            </CardContent>
          </Card>
        </section>
        <section id="attendance" className="scroll-mt-6">
          <h2 className="mb-4 text-xl font-semibold">Attendance</h2>
          {loadError ? <p role="alert" className="text-destructive">Could not load attendance. Please try again.</p> : null}
          {!loadError && records.length === 0 ? (
            <Card>
              <CardContent className="text-muted-foreground">
                No records available.
              </CardContent>
            </Card>
          ) : null}
          {records.length > 0 ? (
            <Card>
              <CardContent className="overflow-x-auto p-0">
                <table className="w-full text-left">
                  <thead className="text-muted-foreground">
                    <tr>
                      <th className="p-3">Module</th>
                      <th className="p-3">Class</th>
                      <th className="p-3">Date and time</th>
                      <th className="p-3">Status</th>
                    </tr>
                  </thead>
                  <tbody>
                    {pageRecords.map((record) => (
                      <tr key={record.id} className="border-t">
                        <td className="p-3 font-medium">{record.module}</td>
                        <td className="p-3">{record.classType}</td>
                        <td className="p-3">{record.startTime}–{record.endTime}</td>
                        <td className="p-3">{record.present ? "Present" : "Absent"}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </CardContent>
            </Card>
          ) : null}
          {pageCount > 1 ? (
            <div className="mt-4 flex items-center justify-between">
              <p className="text-sm text-muted-foreground">
                Page {page + 1} of {pageCount}
              </p>
              <div className="flex gap-2">
                <Button
                  variant="outline"
                  size="icon"
                  disabled={page === 0}
                  onClick={() => setPage((current) => current - 1)}
                  aria-label="Previous page"
                >
                  <ChevronLeft aria-hidden="true" />
                </Button>
                <Button
                  variant="outline"
                  size="icon"
                  disabled={page >= pageCount - 1}
                  onClick={() => setPage((current) => current + 1)}
                  aria-label="Next page"
                >
                  <ChevronRight aria-hidden="true" />
                </Button>
              </div>
            </div>
          ) : null}
        </section>
      </div>
    </main>
  );
}
