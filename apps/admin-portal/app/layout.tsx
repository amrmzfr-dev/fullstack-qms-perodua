import type { ReactNode } from "react";

interface RootLayoutProps {
  children: ReactNode;
}

export default function RootLayout({ children }: RootLayoutProps): JSX.Element {
  return (
    <html lang="en">
      <body>
        {/* TODO: wire Tailwind global styles */}
        {children}
      </body>
    </html>
  );
}
