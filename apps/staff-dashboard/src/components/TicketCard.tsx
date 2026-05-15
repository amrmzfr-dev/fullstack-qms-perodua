import type { QueueTicket } from "../types/queue";

interface TicketCardProps {
  ticket: QueueTicket;
}

const statusClassMap: Record<QueueTicket["status"], string> = {
  waiting: "bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-200",
  serving: "bg-blue-100 text-blue-800 dark:bg-blue-900 dark:text-blue-200",
  completed: "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-200",
  cancelled: "bg-red-100 text-red-800 dark:bg-red-900 dark:text-red-200"
};

export function TicketCard({ ticket }: TicketCardProps): JSX.Element {
  return (
    <div className="rounded-lg border border-slate-200 bg-white p-4 shadow-sm dark:border-slate-800 dark:bg-slate-900">
      <div className="mb-2 flex items-center justify-between">
        <h3 className="text-lg font-semibold text-slate-900 dark:text-slate-100">{ticket.ticket_number}</h3>
        <span className={`rounded-full px-2 py-1 text-xs font-medium ${statusClassMap[ticket.status]}`}>{ticket.status}</span>
      </div>
      <p className="text-sm text-slate-700 dark:text-slate-300">Service: {ticket.service_type}</p>
      <p className="text-sm text-slate-700 dark:text-slate-300">Registered: {new Date(ticket.registered_at).toLocaleString()}</p>
    </div>
  );
}
