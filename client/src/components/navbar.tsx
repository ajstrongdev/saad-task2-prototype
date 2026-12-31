import { Button } from "@/components/ui/button";
import { LogOut } from "lucide-react";
import { Link, useNavigate } from "@tanstack/react-router";
import { API_URL } from "@/lib/types";

const Navbar = ({ currentPage }: { currentPage: string }) => {
  const navigate = useNavigate();
  const signOut = async () => {
    await fetch(`${API_URL}/auth/logout`, { method: "POST", credentials: "include" });
    await navigate({ to: "/" });
  };
  return (
    <div className="border-b bg-background">
      <div className="mx-auto flex max-w-6xl flex-col gap-4 px-6 py-5 sm:flex-row sm:items-center sm:justify-between">
        <div className="text-lg font-semibold">Attendance Monitoring System</div>
        <div className="flex items-center gap-2">
          <Button
            nativeButton={false}
            render={<Link to="/dashboard" />}
            type="button"
            variant="ghost"
            aria-current="page"
            className={
              currentPage === "home"
                ? "bg-primary/10 text-primary hover:bg-primary/15 hover:text-primary"
                : ""
            }
          >
            Home
          </Button>
          <Button
            nativeButton={false}
            render={<a href="/dashboard#attendance" />}
            type="button"
            variant="ghost"
            className={
              currentPage === "attendance"
                ? "bg-primary/10 text-primary hover:bg-primary/15 hover:text-primary"
                : ""
            }
          >
            My Attendance
          </Button>
          <Button type="button" variant="ghost" onClick={signOut} aria-label="Sign out">
            <LogOut className="h-4 w-4" />
          </Button>
        </div>
      </div>
    </div>
  );
};

export default Navbar;
