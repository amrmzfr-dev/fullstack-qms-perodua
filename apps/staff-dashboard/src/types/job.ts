export type JobStatus =
  | "pending"
  | "assigned"
  | "in_progress"
  | "waiting_parts"
  | "qc"
  | "done"
  | "cancelled";

export interface Job {
  id: string;
  branch_id: string;
  booking_id?: string;
  bay_id?: string;
  technician_id?: string;
  car_plate: string;
  service_type: string;
  status: JobStatus;
  notes?: string;
  assigned_at?: string;
  started_at?: string;
  completed_at?: string;
  created_at: string;
  updated_at: string;
  technician_name?: string;
  bay_label?: string;
  bay_number?: number;
}

export interface Bay {
  id: string;
  branch_id: string;
  bay_number: number;
  label: string;
  is_active: boolean;
  current_job?: Job;
}

export interface Technician {
  id: string;
  branch_id: string;
  name: string;
  employee_id: string;
  is_active: boolean;
}

export interface Branch {
  id: string;
  name: string;
  address: string;
  state: string;
  is_active: boolean;
  daily_capacity: number;
  created_at: string;
  active_bays_count?: number;
}
