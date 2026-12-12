const systemMarks = ["EXPOSURE", "WORK", "RECOVERY"];

export default function HomePage() {
  return (
    <div className="min-h-screen bg-[var(--mineral-paper)] text-forest-charcoal">
      <a className="skip-link" href="#main-content">
        Skip to main content
      </a>
      <header className="border-b border-[var(--line-mineral)] bg-forest-charcoal text-[var(--mineral-paper)]">
        <div className="mx-auto flex w-full max-w-7xl items-center justify-between px-5 py-5 sm:px-8">
          <a
            aria-label="ShadeShift home"
            className="flex items-center gap-3 text-sm font-semibold tracking-[0.08em]"
            href="#main-content"
          >
            <span
              aria-hidden="true"
              className="grid h-9 w-9 place-items-center border border-[var(--industrial-green)] text-[var(--heat-amber)]"
            >
              S
            </span>
            <span>SHADE SHIFT</span>
          </a>
          <p className="font-mono text-[0.65rem] tracking-[0.16em] text-[var(--warm-mineral)] sm:text-xs">
            FIELD OPERATIONS / HEAT INTELLIGENCE
          </p>
        </div>
      </header>

      <main
        id="main-content"
        className="mx-auto w-full max-w-7xl px-5 py-12 sm:px-8 sm:py-20"
      >
        <section
          aria-labelledby="intro-heading"
          className="grid min-h-[32rem] overflow-hidden border border-[var(--line-mineral)] bg-white/35 lg:grid-cols-[1.3fr_0.7fr]"
        >
          <div className="flex flex-col justify-between p-7 sm:p-12">
            <div className="flex items-center gap-3 font-mono text-xs uppercase tracking-[0.14em] text-[var(--charcoal-muted)]">
              <span
                aria-hidden="true"
                className="h-2 w-2 bg-industrial-green"
              />
              Workplace heat intelligence
            </div>
            <div className="max-w-3xl py-16 lg:py-20">
              <p className="mb-5 font-mono text-xs uppercase tracking-[0.18em] text-[var(--safety-red)]">
                Operations foundation / 01
              </p>
              <h1
                className="max-w-2xl text-5xl leading-[1.02] font-medium tracking-[-0.045em] sm:text-7xl"
                id="intro-heading"
              >
                Plan work around the heat.
              </h1>
              <p className="mt-7 max-w-xl text-lg leading-8 text-[var(--charcoal-muted)]">
                ShadeShift is being built to help teams understand workplace
                exposure and plan safer shifts using traceable environmental
                information.
              </p>
            </div>
            <p className="font-mono text-xs uppercase tracking-[0.12em] text-[var(--charcoal-muted)]">
              Human-reviewed decisions / evidence before assurance
            </p>
          </div>

          <aside
            aria-label="ShadeShift design principles"
            className="flex flex-col justify-between border-t border-[var(--line-mineral)] bg-[var(--warm-mineral)] p-7 sm:p-10 lg:border-t-0 lg:border-l"
          >
            <div className="flex items-start justify-between gap-4">
              <p className="font-mono text-xs uppercase tracking-[0.14em] text-[var(--charcoal-muted)]">
                Operating principles
              </p>
              <span className="font-mono text-xs text-[var(--charcoal-muted)]">
                SS / 01
              </span>
            </div>
            <ol className="my-12 space-y-0">
              {systemMarks.map((mark, index) => (
                <li
                  className="flex items-center justify-between border-t border-[var(--line-mineral)] py-5"
                  key={mark}
                >
                  <span className="font-mono text-xs text-[var(--charcoal-muted)]">
                    0{index + 1}
                  </span>
                  <span className="text-sm font-semibold tracking-[0.08em]">
                    {mark}
                  </span>
                  <span aria-hidden="true" className="h-2 w-2 bg-heat-amber" />
                </li>
              ))}
              <li className="border-t border-[var(--line-mineral)] pt-5 text-sm leading-6 text-[var(--charcoal-muted)]">
                No live measurements are connected in this foundation build.
              </li>
            </ol>
            <p className="font-mono text-[0.65rem] uppercase tracking-[0.12em] text-[var(--charcoal-muted)]">
              ShadeShift / workplace safety planning
            </p>
          </aside>
        </section>
      </main>

      <footer className="border-t border-[var(--line-mineral)]">
        <div className="mx-auto flex w-full max-w-7xl flex-col gap-2 px-5 py-5 font-mono text-[0.65rem] uppercase tracking-[0.12em] text-[var(--charcoal-muted)] sm:flex-row sm:items-center sm:justify-between sm:px-8">
          <span>ShadeShift / Foundation milestone</span>
          <span>Measurement status: not connected</span>
        </div>
      </footer>
    </div>
  );
}
