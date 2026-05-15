import { useEffect, useState } from "react";
import { TicketCard } from "../components/TicketCard";
import { fetchActiveTickets } from "../services/api";
import type { QueueTicket } from "../types/queue";

export function QueueBoard(): JSX.Element {
  const [tickets, setTickets] = useState<QueueTicket[]>([]);
  const [loading, setLoading] = useState<boolean>(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let mounted = true;

    const load = async (): Promise<void> => {
      try {
        const data = await fetchActiveTickets("demo-branch");
        if (mounted) {
          setTickets(data);
          setError(null);
        }
      } catch (err) {
        if (mounted) {
          setError(err instanceof Error ? err.message : "Failed loading tickets");
        }
      } finally {
        if (mounted) {
          setLoading(false);
        }
      }
    };

    void load();
    const interval = setInterval(() => {
      void load();
    }, 5000);

    return () => {
      mounted = false;
      clearInterval(interval);
    };
  }, []);

  if (loading) return <main className="p-6">Loading queue...</main>;
  if (error) return <main className="p-6 text-red-600">{error}</main>;

  return (
    <main className="p-6">
      <h1 className="mb-4 text-2xl font-bold text-slate-900 dark:text-slate-100">Queue Board</h1>
      <div className="mb-4 flex flex-wrap gap-3 text-sm">
        <a className="text-blue-600 underline dark:text-blue-400" href="/foreman">
          Foreman bays
        </a>
        <a className="text-blue-600 underline dark:text-blue-400" href="/technician">
          Technician
        </a>
      </div>
      <section className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
        {tickets.map((ticket) => (
          <TicketCard key={ticket.id} ticket={ticket} />
        ))}
      </section>
    </main>
  );
}
