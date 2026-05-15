import { BranchCard } from "../../components/BranchCard";
import { fetchBranches } from "../../lib/api";

export default async function BranchesPage(): Promise<JSX.Element> {
  const branches = await fetchBranches();

  return (
    <main className="p-6">
      <h1 className="mb-4 text-2xl font-semibold">Branches</h1>
      <section className="grid gap-4 md:grid-cols-2">
        {branches.map((branch) => (
          <BranchCard key={branch.id} branch={branch} />
        ))}
      </section>
    </main>
  );
}
