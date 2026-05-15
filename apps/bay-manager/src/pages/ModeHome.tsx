import { Link } from "react-router-dom";

const MODE_KEY = "perodua_bay_manager_mode";

export function ModeHome(): JSX.Element {
  return (
    <main className="flex min-h-full flex-col items-center justify-center gap-6 p-6">
      <h1 className="text-2xl font-semibold">Perodua Bay Manager</h1>
      <p className="max-w-md text-center text-sm text-slate-400">Choose how this workstation is used.</p>
      <div className="flex w-full max-w-md flex-col gap-4">
        <Link
          className="flex min-h-[56px] items-center justify-center rounded-lg bg-blue-600 text-lg font-semibold text-white hover:bg-blue-500"
          to="/foreman"
          onClick={() => localStorage.setItem(MODE_KEY, "foreman")}
        >
          Foreman
        </Link>
        <Link
          className="flex min-h-[56px] items-center justify-center rounded-lg border border-slate-700 text-lg font-semibold hover:bg-slate-900"
          to="/technician"
          onClick={() => localStorage.setItem(MODE_KEY, "technician")}
        >
          Technician
        </Link>
      </div>
    </main>
  );
}
