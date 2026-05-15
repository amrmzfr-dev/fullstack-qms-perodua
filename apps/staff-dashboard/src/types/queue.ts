export const TicketStatus = {
  Waiting: "waiting",
  Serving: "serving",
  Completed: "completed",
  Cancelled: "cancelled"
} as const;

export type TicketStatus = (typeof TicketStatus)[keyof typeof TicketStatus];

export const ServiceType = {
  Basic: "basic",
  Major: "major"
} as const;

export type ServiceType = (typeof ServiceType)[keyof typeof ServiceType];

export interface QueueTicket {
  id: string;
  branch_id: string;
  booking_id: string | null;
  bay_id: string | null;
  ticket_number: string;
  status: TicketStatus;
  service_type: ServiceType;
  registered_at: string;
  called_at: string | null;
  completed_at: string | null;
}
