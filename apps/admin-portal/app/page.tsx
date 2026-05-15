import Link from "next/link";

export default function HomePage(): JSX.Element {
  return (
    <main className="p-6">
      <h1 className="mb-3 text-2xl font-semibold">Perodua QMS Admin Portal</h1>
      <ul className="space-y-2">
        <li>
          <Link href="/branches">Go to Branches</Link>
        </li>
        <li>
          <Link href="/analytics">Go to Analytics</Link>
        </li>
      </ul>
    </main>
  );
}
