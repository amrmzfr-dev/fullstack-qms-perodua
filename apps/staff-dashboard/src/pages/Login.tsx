import { FormEvent, useState } from "react";
import { useNavigate } from "react-router-dom";

export function Login(): JSX.Element {
  const navigate = useNavigate();
  const [phone, setPhone] = useState<string>("");
  const [pin, setPin] = useState<string>("");

  const onSubmit = (event: FormEvent<HTMLFormElement>): void => {
    event.preventDefault();
    // TODO: integrate with P Circle staff auth
    localStorage.setItem("pcircle_token", `fake-token:${phone}:${pin}`);
    void navigate("/");
  };

  return (
    <main className="mx-auto max-w-md p-6">
      <h1 className="mb-4 text-2xl font-bold text-slate-900 dark:text-slate-100">Staff Login</h1>
      <form className="space-y-3" onSubmit={onSubmit}>
        <input className="w-full rounded border p-2" type="tel" placeholder="Phone" value={phone} onChange={(e) => setPhone(e.target.value)} required />
        <input className="w-full rounded border p-2" type="password" placeholder="PIN" value={pin} onChange={(e) => setPin(e.target.value)} required />
        <button className="rounded bg-slate-900 px-4 py-2 text-white dark:bg-slate-200 dark:text-slate-900" type="submit">
          Sign In
        </button>
      </form>
    </main>
  );
}
