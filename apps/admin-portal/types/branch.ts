export interface Branch {
  id: string;
  name: string;
  address: string;
  state: string;
  is_active: boolean;
  active_bays_count: number;
  daily_capacity?: number;
  created_at: string;
}
