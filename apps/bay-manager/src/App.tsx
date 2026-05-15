import { Route, Routes } from "react-router-dom";
import { ForemanBayBoard } from "./pages/ForemanBayBoard";
import { ModeHome } from "./pages/ModeHome";
import { TechMyJob } from "./pages/TechMyJob";

export function App(): JSX.Element {
  return (
    <div className="h-full">
      <Routes>
        <Route path="/" element={<ModeHome />} />
        <Route path="/foreman" element={<ForemanBayBoard />} />
        <Route path="/technician" element={<TechMyJob />} />
      </Routes>
    </div>
  );
}
