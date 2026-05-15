import { BranchCard } from "../../components/BranchCard";
import { fetchBranches } from "../../lib/api";

export const dynamic = "force-dynamic";

export default async function BranchesPage(): Promise<JSX.Element> {
  const branches = await fetchBranches();

  return (
    <main className="p-6">
      <h1 className="mb-4 text-2xl font-semibold">Branches</h1>
      {branches.length === 0 ? (
        <p className="text-sm text-neutral-500 dark:text-neutral-400">
          No branches available. Start the API stack to load branch data.
        </p>
      ) : (
        <section className="grid gap-4 md:grid-cols-2">
          {branches.map((branch) => (
            <BranchCard key={branch.id} branch={branch} />
          ))}
        </section>
      )}
    </main>
  );
}
