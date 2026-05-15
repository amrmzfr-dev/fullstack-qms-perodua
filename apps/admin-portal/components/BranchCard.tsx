import type { Branch } from "../types/branch";

interface BranchCardProps {
  branch: Branch;
}

export function BranchCard({ branch }: BranchCardProps): JSX.Element {
  return (
    <article className="rounded-lg border border-slate-200 bg-white p-4 dark:border-slate-700 dark:bg-slate-900">
      <h3 className="text-lg font-medium">{branch.name}</h3>
      <p>{branch.state}</p>
      <p>Active Bays: {branch.active_bays_count}</p>
      <span className={branch.is_active ? "text-green-600" : "text-slate-500"}>{branch.is_active ? "Active" : "Inactive"}</span>
    </article>
  );
}
