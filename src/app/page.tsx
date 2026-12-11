export default function Home() {
  return (
    <main className="mx-auto flex min-h-screen max-w-2xl flex-col items-center justify-center gap-4 p-8 text-center">
      <h1 className="text-4xl font-bold">Hack Brasil — QKV</h1>
      <p className="text-neutral-400">Projeto base pronto. Aqui entra o produto.</p>
      <a href="/api/health" className="text-sm text-emerald-400 underline">
        /api/health
      </a>
    </main>
  );
}
