import { Route, Routes } from "react-router-dom";
import { ForemanBayBoard } from "./pages/ForemanBayBoard";
import { Login } from "./pages/Login";
import { QueueBoard } from "./pages/QueueBoard";
import { TechMyJob } from "./pages/TechMyJob";

export function App(): JSX.Element {
  return (
    <div className="min-h-full bg-slate-50 text-slate-900 dark:bg-slate-950 dark:text-slate-100">
      <Routes>
        <Route path="/login" element={<Login />} />
        <Route path="/" element={<QueueBoard />} />
        <Route path="/foreman" element={<ForemanBayBoard />} />
        <Route path="/technician" element={<TechMyJob />} />
      </Routes>
    </div>
  );
}
