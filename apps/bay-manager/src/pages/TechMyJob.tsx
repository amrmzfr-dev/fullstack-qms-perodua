import { useCallback, useEffect, useMemo, useState } from "react";
import { Link } from "react-router-dom";
import { UserRound } from "lucide-react";
import { fetchBranches, fetchMyJob, fetchTechnicians, updateJobStatus } from "../lib/api";
import type { Job, Technician } from "../types/job";

const BRANCH_STORAGE = "perodua_branch_id";
const TECH_STORAGE = "perodua_technician_id";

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

export function TechMyJob(): JSX.Element {
  const [branchId, setBranchId] = useState<string>(() => localStorage.getItem(BRANCH_STORAGE) ?? "");
  const [branches, setBranches] = useState<{ id: string; name: string }[]>([]);
  const [technicians, setTechnicians] = useState<Technician[]>([]);
  const [techId, setTechId] = useState<string>(() => localStorage.getItem(TECH_STORAGE) ?? "");
  const [job, setJob] = useState<Job | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState<boolean>(false);

  useEffect(() => {
    let cancelled = false;
    void (async () => {
      try {
        const list = await fetchBranches();
        if (cancelled) return;
        setBranches(list.map((b) => ({ id: b.id, name: b.name })));
        const saved = localStorage.getItem(BRANCH_STORAGE);
        const pick = saved && list.some((b) => b.id === saved) ? saved : list[0]?.id ?? "";
        setBranchId(pick);
        if (pick) localStorage.setItem(BRANCH_STORAGE, pick);
      } catch (e) {
        if (!cancelled) setError(e instanceof Error ? e.message : "Failed branches");
      }
    })();
    return () => {
      cancelled = true;
    };
  }, []);

  useEffect(() => {
    if (!branchId) return;
    let cancelled = false;
    void (async () => {
      try {
        const list = await fetchTechnicians(branchId);
        if (!cancelled) setTechnicians(list);
      } catch (e) {
        if (!cancelled) setError(e instanceof Error ? e.message : "Failed technicians");
      }
    })();
    return () => {
      cancelled = true;
    };
  }, [branchId]);

  const refresh = useCallback(async (): Promise<void> => {
    if (!techId) {
      setJob(null);
      return;
    }
    try {
      const j = await fetchMyJob(techId);
      setJob(j);
      setError(null);
    } catch (e) {
      setError(e instanceof Error ? e.message : "Failed to load job");
    }
  }, [techId]);

  useEffect(() => {
    void refresh();
    const id = window.setInterval(() => void refresh(), 15000);
    return () => window.clearInterval(id);
  }, [refresh]);

  const selectedName = useMemo(() => technicians.find((t) => t.id === techId)?.name, [technicians, techId]);

  const onSelectTech = (id: string): void => {
    setTechId(id);
    localStorage.setItem(TECH_STORAGE, id);
  };

  const clearTech = (): void => {
    setTechId("");
    localStorage.removeItem(TECH_STORAGE);
  };

  const act = async (status: Job["status"]): Promise<void> => {
    if (!job) return;
    setPending(true);
    try {
      await updateJobStatus(job.id, status);
      await refresh();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Update failed");
    } finally {
      setPending(false);
    }
  };

  return (
    <main className="flex min-h-full flex-col bg-slate-50 p-4 text-slate-900 dark:bg-slate-950 dark:text-slate-100 md:p-6">
      <header className="mb-6 flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-2">
          <UserRound className="h-6 w-6" aria-hidden />
          <h1 className="text-xl font-semibold md:text-2xl">My job</h1>
        </div>
        <div className="flex flex-wrap items-center gap-3 text-sm">
          <label className="flex items-center gap-2">
            <span className="text-slate-600 dark:text-slate-400">Branch</span>
            <select
              className="min-h-[48px] rounded-md border border-slate-300 bg-white px-2 py-2 dark:border-slate-700 dark:bg-slate-900"
              value={branchId}
              onChange={(e) => {
                const id = e.target.value;
                setBranchId(id);
                localStorage.setItem(BRANCH_STORAGE, id);
              }}
            >
              {branches.map((b) => (
                <option key={b.id} value={b.id}>
                  {b.name}
                </option>
              ))}
            </select>
          </label>
          <label className="flex items-center gap-2">
            <span className="text-slate-600 dark:text-slate-400">Technician</span>
            <select
              className="min-h-[48px] rounded-md border border-slate-300 bg-white px-2 py-2 dark:border-slate-700 dark:bg-slate-900"
              value={techId}
              onChange={(e) => onSelectTech(e.target.value)}
            >
              <option value="">Select…</option>
              {technicians.map((t) => (
                <option key={t.id} value={t.id}>
                  {t.name}
                </option>
              ))}
            </select>
          </label>
          <button
            type="button"
            className="text-blue-600 underline dark:text-blue-400"
            onClick={clearTech}
          >
            Switch technician
          </button>
          <Link className="text-blue-400 underline" to="/foreman">
            Foreman board
          </Link>
          <Link className="text-blue-400 underline" to="/">
            Home
          </Link>
        </div>
      </header>

      {!branchId ? (
        <p className="text-sm text-amber-700 dark:text-amber-300">Loading branch…</p>
      ) : null}

      {error ? (
        <p className="mb-4 rounded-md border border-red-300 bg-red-50 p-3 text-sm text-red-800 dark:border-red-900 dark:bg-red-950 dark:text-red-200">
          {error}
        </p>
      ) : null}

      <div className="flex flex-1 flex-col items-center justify-center">
        {!techId ? (
          <p className="text-center text-lg text-slate-600 dark:text-slate-400">Pick your name to continue.</p>
        ) : !job ? (
          <div className="max-w-lg text-center">
            <p className="text-2xl font-semibold">No job assigned</p>
            <p className="mt-2 text-slate-600 dark:text-slate-400">{selectedName}</p>
          </div>
        ) : (
          <div className="w-full max-w-xl space-y-4 rounded-xl border border-slate-200 bg-white p-6 shadow-sm dark:border-slate-800 dark:bg-slate-900">
            <div className="flex items-center justify-between gap-2">
              <p className="font-mono text-3xl font-bold tracking-wide">{job.car_plate}</p>
              <span className={statusBadgeClass(job.status)}>{job.status}</span>
            </div>
            <p className="text-lg">{job.service_type}</p>
            <p className="text-slate-600 dark:text-slate-400">
              Bay {job.bay_number ?? "—"} {job.bay_label ? `(${job.bay_label})` : ""}
            </p>
            <div>
              <p className="text-sm font-medium text-slate-500">Notes</p>
              <p className="mt-1 min-h-[48px] rounded-md border border-slate-200 bg-slate-50 p-3 text-sm dark:border-slate-800 dark:bg-slate-950">
                {job.notes?.trim() ? job.notes : "—"}
              </p>
            </div>
            {job.status === "assigned" ? (
              <button
                type="button"
                className="min-h-[48px] w-full rounded-md bg-yellow-500 px-4 py-3 text-base font-semibold text-slate-900 disabled:opacity-50"
                disabled={pending}
                onClick={() => void act("in_progress")}
              >
                Start job
              </button>
            ) : null}
            {job.status === "in_progress" ? (
              <div className="grid gap-3 sm:grid-cols-2">
                <button
                  type="button"
                  className="min-h-[48px] rounded-md bg-orange-500 px-4 py-3 text-base font-semibold text-white disabled:opacity-50"
                  disabled={pending}
                  onClick={() => void act("waiting_parts")}
                >
                  Parts needed
                </button>
                <button
                  type="button"
                  className="min-h-[48px] rounded-md bg-green-600 px-4 py-3 text-base font-semibold text-white disabled:opacity-50"
                  disabled={pending}
                  onClick={() => void act("done")}
                >
                  Job done
                </button>
              </div>
            ) : null}
            {job.status === "waiting_parts" ? (
              <button
                type="button"
                className="min-h-[48px] w-full rounded-md bg-blue-600 px-4 py-3 text-base font-semibold text-white disabled:opacity-50"
                disabled={pending}
                onClick={() => void act("in_progress")}
              >
                Resume
              </button>
            ) : null}
            {job.status === "done" ? (
              <p className="text-sm text-slate-600 dark:text-slate-400">
                Completed {job.completed_at ? new Date(job.completed_at).toLocaleString() : "—"}
              </p>
            ) : null}
          </div>
        )}
      </div>
    </main>
  );
}
