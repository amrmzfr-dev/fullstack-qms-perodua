import axios from "axios";
import type { Branch, Bay, Job, Technician } from "../types/job";

export const api = axios.create({ baseURL: "/api/v1" });

api.interceptors.request.use((config) => {
  const token = localStorage.getItem("pcircle_token");
  config.headers.Authorization = token ? `Bearer ${token}` : "Bearer kiosk-placeholder";
  return config;
});

export async function fetchBranches(): Promise<Branch[]> {
  const response = await api.get<{ branches: Branch[] }>("/branches/");
  return response.data.branches;
}

export async function fetchBays(branchId: string): Promise<Bay[]> {
  const response = await api.get<{ bays: Bay[] }>(`/bays?branch_id=${encodeURIComponent(branchId)}`);
  return response.data.bays;
}

export async function fetchUnassignedJobs(branchId: string): Promise<Job[]> {
  const response = await api.get<{ jobs: Job[] }>(
    `/jobs/unassigned?branch_id=${encodeURIComponent(branchId)}`
  );
  return response.data.jobs;
}

export async function fetchTechnicians(branchId: string): Promise<Technician[]> {
  const response = await api.get<{ technicians: Technician[] }>(
    `/technicians?branch_id=${encodeURIComponent(branchId)}`
  );
  return response.data.technicians;
}

export async function createJob(payload: {
  branch_id: string;
  booking_id?: string;
  car_plate: string;
  service_type: string;
  bay_id?: string;
  technician_id?: string;
}): Promise<Job> {
  const response = await api.post<{ job: Job }>("/jobs", payload);
  return response.data.job;
}

export async function assignJob(jobId: string, bayId: string, technicianId: string): Promise<Job> {
  const response = await api.put<{ job: Job }>(`/jobs/${jobId}/assign`, {
    bay_id: bayId,
    technician_id: technicianId
  });
  return response.data.job;
}

export async function updateJobStatus(jobId: string, status: Job["status"], notes?: string): Promise<Job> {
  const response = await api.put<{ job: Job }>(`/jobs/${jobId}/status`, {
    status,
    notes
  });
  return response.data.job;
}

export async function fetchMyJob(technicianId: string): Promise<Job | null> {
  const response = await api.get<{ job: Job | null }>(
    `/jobs/my?technician_id=${encodeURIComponent(technicianId)}`
  );
  return response.data.job;
}
