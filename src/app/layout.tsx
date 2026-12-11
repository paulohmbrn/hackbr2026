import "./globals.css";
import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Hack Brasil — QKV",
  description: "Projeto base do time QKV para a final do Hack Brasil 2026",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="pt-BR">
      <body className="min-h-screen bg-neutral-950 text-neutral-100 antialiased">{children}</body>
    </html>
  );
}
