import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { Link } from "react-router-dom";
import { Wrench } from "lucide-react";
import {
  assignJob,
  createJob,
  fetchBranches,
  fetchBays,
  fetchTechnicians,
  fetchUnassignedJobs
} from "../lib/api";
import { notifyJobUpdate } from "../lib/notify";
import type { Bay, Job, Technician } from "../types/job";

const BRANCH_STORAGE = "perodua_branch_id";

function statusBadgeClass(status: Job["status"]): string {
  const base = "rounded-full px-2 py-0.5 text-xs font-medium";
  const map: Record<Job["status"], string> = {
    pending: "bg-slate-200 text-slate-800 dark:bg-slate-700 dark:text-slate-100",
    assigned: "bg-blue-500/20 text-blue-700 dark:text-blue-300",
    in_progress: "bg-yellow-500/20 text-yellow-800 dark:text-yellow-200",
    waiting_parts: "bg-orange-500/20 text-orange-800 dark:text-orange-200",
    qc: "bg-purple-500/20 text-purple-800 dark:text-purple-200",
    done: "bg-green-500/20 text-green-800 dark:text-green-200",
    cancelled: "bg-red-500/20 text-red-800 dark:text-red-200"
  };
  return `${base} ${map[status]}`;
}

function formatElapsed(fromIso?: string): string {
  if (!fromIso) return "—";
  const start = new Date(fromIso).getTime();
  const diff = Date.now() - start;
  const m = Math.floor(diff / 60000);
  if (m < 60) return `${m}m`;
  const h = Math.floor(m / 60);
  return `${h}h ${m % 60}m`;
}

export function ForemanBayBoard(): JSX.Element {
  const [branchId, setBranchId] = useState<string>(() => localStorage.getItem(BRANCH_STORAGE) ?? "");
  const [branches, setBranches] = useState<{ id: string; name: string }[]>([]);
  const [unassigned, setUnassigned] = useState<Job[]>([]);
  const [bays, setBays] = useState<Bay[]>([]);
  const [technicians, setTechnicians] = useState<Technician[]>([]);
  const [error, setError] = useState<string | null>(null);
  const [assignJobId, setAssignJobId] = useState<string | null>(null);
  const [assignBayId, setAssignBayId] = useState<string>("");
  const [assignTechId, setAssignTechId] = useState<string>("");
  const [manualOpen, setManualOpen] = useState<boolean>(false);
  const [manualPlate, setManualPlate] = useState<string>("");
  const [manualService, setManualService] = useState<string>("basic");
  const [manualBayId, setManualBayId] = useState<string>("");
  const [manualTechId, setManualTechId] = useState<string>("");
  const [busy, setBusy] = useState<boolean>(false);
  const lastStatusRef = useRef<Record<string, string>>({});

  useEffect(() => {
    let cancelled = false;
    void (async () => {
      try {
        const list = await fetchBranches();
        if (cancelled) return;
        setBranches(list.map((b) => ({ id: b.id, name: b.name })));
        const saved = localStorage.getItem(BRANCH_STORAGE);
        const pick = saved && list.some((b) => b.id === saved) ? saved : list[0]?.id;
        if (pick) {
          setBranchId(pick);
          localStorage.setItem(BRANCH_STORAGE, pick);
        }
      } catch (e) {
        if (!cancelled) {
          setError(e instanceof Error ? e.message : "Failed to load branches");
        }
      }
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  const refresh = useCallback(async (): Promise<void> => {
    if (!branchId) return;
    try {
      const [u, b, t] = await Promise.all([
        fetchUnassignedJobs(branchId),
        fetchBays(branchId),
        fetchTechnicians(branchId)
      ]);
      const next: Record<string, string> = {};
      const plates: Record<string, string> = {};
      for (const job of u) {
        next[job.id] = job.status;
        plates[job.id] = job.car_plate;
      }
      for (const bay of b) {
        const job = bay.current_job;
        if (job) {
          next[job.id] = job.status;
          plates[job.id] = job.car_plate;
        }
      }
      const prev = lastStatusRef.current;
      if (Object.keys(prev).length > 0) {
        for (const [id, st] of Object.entries(next)) {
          const before = prev[id];
          if (before && before !== st) {
            const plate = plates[id] ?? "Vehicle";
            void notifyJobUpdate("Job status changed", `${plate}: ${before} → ${st}`);
          }
        }
      }
      lastStatusRef.current = next;
      setUnassigned(u);
      setBays(b);
      setTechnicians(t);
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : "Refresh failed");
    }
  }, [branchId]);

  useEffect(() => {
    void refresh();
    const id = window.setInterval(() => {
      void refresh();
    }, 15000);
    return () => window.clearInterval(id);
  }, [refresh]);

  const availableBays = useMemo(
    () => bays.filter((bay) => bay.is_active && !bay.current_job),
    [bays]
  );

  const onBranchChange = (id: string): void => {
    setBranchId(id);
    localStorage.setItem(BRANCH_STORAGE, id);
  };

  const openAssign = (jobId: string): void => {
    setAssignJobId(jobId);
    setAssignBayId(availableBays[0]?.id ?? "");
    setAssignTechId(technicians[0]?.id ?? "");
  };

  const confirmAssign = async (): Promise<void> => {
    if (!assignJobId || !assignBayId || !assignTechId) return;
    setBusy(true);
    try {
      await assignJob(assignJobId, assignBayId, assignTechId);
      setAssignJobId(null);
      await refresh();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Assign failed");
    } finally {
      setBusy(false);
    }
  };

  const submitManual = async (): Promise<void> => {
    if (!branchId || !manualPlate.trim()) return;
    setBusy(true);
    try {
      const payload: Parameters<typeof createJob>[0] = {
        branch_id: branchId,
        car_plate: manualPlate.trim(),
        service_type: manualService
      };
      if (manualBayId && manualTechId) {
        payload.bay_id = manualBayId;
        payload.technician_id = manualTechId;
      }
      await createJob(payload);
      setManualOpen(false);
      setManualPlate("");
      setManualBayId("");
      setManualTechId("");
      await refresh();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Create job failed");
    } finally {
      setBusy(false);
    }
  };

  return (
    <main className="min-h-full bg-slate-50 p-4 text-slate-900 dark:bg-slate-950 dark:text-slate-100 md:p-6">
      <header className="mb-6 flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-2">
          <Wrench className="h-6 w-6" aria-hidden />
          <h1 className="text-xl font-semibold md:text-2xl">Foreman bay board</h1>
        </div>
        <div className="flex flex-wrap items-center gap-3">
          <label className="flex items-center gap-2 text-sm">
            <span className="text-slate-600 dark:text-slate-400">Branch</span>
            <select
              className="rounded-md border border-slate-300 bg-white px-2 py-1 text-sm dark:border-slate-700 dark:bg-slate-900"
              value={branchId}
              onChange={(e) => onBranchChange(e.target.value)}
            >
              {branches.map((b) => (
                <option key={b.id} value={b.id}>
                  {b.name}
                </option>
              ))}
            </select>
          </label>
          <Link className="text-sm text-blue-400 underline" to="/technician">
            Technician view
          </Link>
          <Link className="text-sm text-blue-400 underline" to="/">
            Home
          </Link>
        </div>
      </header>

      {error ? (
        <p className="mb-4 rounded-md border border-red-300 bg-red-50 p-3 text-sm text-red-800 dark:border-red-900 dark:bg-red-950 dark:text-red-200">
          {error}
        </p>
      ) : null}

      <section className="mb-8">
        <h2 className="mb-3 text-lg font-medium">Unassigned jobs</h2>
        <div className="flex gap-3 overflow-x-auto pb-2">
          {unassigned.length === 0 ? (
            <p className="text-sm text-slate-600 dark:text-slate-400">No pending jobs.</p>
          ) : (
            unassigned.map((job) => (
              <article
                key={job.id}
                className="min-w-[220px] rounded-lg border border-slate-200 bg-white p-3 shadow-sm dark:border-slate-800 dark:bg-slate-900"
              >
                <p className="font-mono text-lg font-semibold">{job.car_plate}</p>
                <p className="text-sm text-slate-600 dark:text-slate-400">{job.service_type}</p>
                <p className="mt-1 text-xs text-slate-500">
                  Queued {new Date(job.created_at).toLocaleString()}
                </p>
                <button
                  type="button"
                  className="mt-3 min-h-[48px] w-full rounded-md bg-blue-600 px-3 py-2 text-sm font-medium text-white hover:bg-blue-700 disabled:opacity-50"
                  disabled={availableBays.length === 0 || technicians.length === 0 || busy}
                  onClick={() => openAssign(job.id)}
                >
                  Assign
                </button>
              </article>
            ))
          )}
        </div>
        <button
          type="button"
          className="mt-4 rounded-md border border-slate-300 px-4 py-2 text-sm font-medium hover:bg-slate-100 dark:border-slate-700 dark:hover:bg-slate-900"
          onClick={() => setManualOpen(true)}
        >
          Manual job
        </button>
      </section>

      <section>
        <h2 className="mb-3 text-lg font-medium">Bays</h2>
        <div className="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
          {bays.map((bay) => (
            <article
              key={bay.id}
              className="rounded-lg border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900"
            >
              <div className="mb-2 flex items-center justify-between">
                <h3 className="font-semibold">{bay.label}</h3>
                {!bay.current_job ? (
                  <span className="rounded-full bg-green-500/15 px-2 py-0.5 text-xs font-medium text-green-800 dark:text-green-200">
                    Available
                  </span>
                ) : (
                  <span className={statusBadgeClass(bay.current_job.status)}>{bay.current_job.status}</span>
                )}
              </div>
              {bay.current_job ? (
                <div className="space-y-1 text-sm">
                  <p className="font-mono text-base font-medium">{bay.current_job.car_plate}</p>
                  <p>{bay.current_job.service_type}</p>
                  <p className="text-slate-600 dark:text-slate-400">
                    {bay.current_job.technician_name ?? "Technician"}
                  </p>
                  <p className="text-xs text-slate-500">
                    Elapsed {formatElapsed(bay.current_job.started_at ?? bay.current_job.assigned_at)}
                  </p>
                </div>
              ) : (
                <p className="text-sm text-slate-600 dark:text-slate-400">No active job</p>
              )}
            </article>
          ))}
        </div>
      </section>

      {assignJobId ? (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4">
          <div className="w-full max-w-md rounded-lg bg-white p-4 shadow-lg dark:bg-slate-900">
            <h3 className="mb-3 text-lg font-semibold">Assign job</h3>
            <label className="mb-2 block text-sm">
              Bay
              <select
                className="mt-1 w-full rounded-md border border-slate-300 bg-white px-2 py-2 dark:border-slate-700 dark:bg-slate-950"
                value={assignBayId}
                onChange={(e) => setAssignBayId(e.target.value)}
              >
                {availableBays.map((b) => (
                  <option key={b.id} value={b.id}>
                    {b.label}
                  </option>
                ))}
              </select>
            </label>
            <label className="mb-4 block text-sm">
              Technician
              <select
                className="mt-1 w-full rounded-md border border-slate-300 bg-white px-2 py-2 dark:border-slate-700 dark:bg-slate-950"
                value={assignTechId}
                onChange={(e) => setAssignTechId(e.target.value)}
              >
                {technicians.map((t) => (
                  <option key={t.id} value={t.id}>
                    {t.name}
                  </option>
                ))}
              </select>
            </label>
            <div className="flex justify-end gap-2">
              <button
                type="button"
                className="rounded-md px-3 py-2 text-sm text-slate-700 hover:bg-slate-100 dark:text-slate-200 dark:hover:bg-slate-800"
                onClick={() => setAssignJobId(null)}
              >
                Cancel
              </button>
              <button
                type="button"
                className="rounded-md bg-blue-600 px-3 py-2 text-sm font-medium text-white disabled:opacity-50"
                disabled={!assignBayId || !assignTechId || busy}
                onClick={() => void confirmAssign()}
              >
                Confirm
              </button>
            </div>
          </div>
        </div>
      ) : null}

      {manualOpen ? (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4">
          <div className="w-full max-w-md rounded-lg bg-white p-4 shadow-lg dark:bg-slate-900">
            <h3 className="mb-3 text-lg font-semibold">Manual job</h3>
            <label className="mb-2 block text-sm">
              Car plate
              <input
                className="mt-1 w-full rounded-md border border-slate-300 bg-white px-2 py-2 dark:border-slate-700 dark:bg-slate-950"
                value={manualPlate}
                onChange={(e) => setManualPlate(e.target.value)}
              />
            </label>
            <label className="mb-2 block text-sm">
              Service type
              <select
                className="mt-1 w-full rounded-md border border-slate-300 bg-white px-2 py-2 dark:border-slate-700 dark:bg-slate-950"
                value={manualService}
                onChange={(e) => setManualService(e.target.value)}
              >
                <option value="basic">basic</option>
                <option value="major">major</option>
              </select>
            </label>
            <label className="mb-2 block text-sm">
              Bay (optional)
              <select
                className="mt-1 w-full rounded-md border border-slate-300 bg-white px-2 py-2 dark:border-slate-700 dark:bg-slate-950"
                value={manualBayId}
                onChange={(e) => setManualBayId(e.target.value)}
              >
                <option value="">Unassigned</option>
                {availableBays.map((b) => (
                  <option key={b.id} value={b.id}>
                    {b.label}
                  </option>
                ))}
              </select>
            </label>
            <label className="mb-4 block text-sm">
              Technician (optional)
              <select
                className="mt-1 w-full rounded-md border border-slate-300 bg-white px-2 py-2 dark:border-slate-700 dark:bg-slate-950"
                value={manualTechId}
                onChange={(e) => setManualTechId(e.target.value)}
              >
                <option value="">—</option>
                {technicians.map((t) => (
                  <option key={t.id} value={t.id}>
                    {t.name}
                  </option>
                ))}
              </select>
            </label>
            <p className="mb-3 text-xs text-slate-500">
              If both bay and technician are chosen, the job is created as assigned.
            </p>
            <div className="flex justify-end gap-2">
              <button
                type="button"
                className="rounded-md px-3 py-2 text-sm"
                onClick={() => setManualOpen(false)}
              >
                Cancel
              </button>
              <button
                type="button"
                className="rounded-md bg-blue-600 px-3 py-2 text-sm font-medium text-white disabled:opacity-50"
                disabled={busy}
                onClick={() => void submitManual()}
              >
                Create
              </button>
            </div>
          </div>
        </div>
      ) : null}
    </main>
  );
}
