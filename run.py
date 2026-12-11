import argparse, datetime, json, os, subprocess, sys
from pathlib import Path
from aocd import get_data, submit


def default_year():
    """AoC runs in December: use this year in December, otherwise last year."""
    t = datetime.date.today()
    return t.year if t.month == 12 else t.year - 1


EPILOG = """\
usage examples:
  python run.py 1                           # run all accounts, show both parts
  python run.py 1 --part b                  # run all accounts, show only part b
  python run.py 1 --user github             # run just one account, no submission
  python run.py 1 --user github --submit b  # run it, then submit part b for github only
  python run.py 2 --fetch-example           # scrape the puzzle's example(s) into inputs/<year>/
  python run.py 2 -f --overwrite            # re-scrape (e.g. after part b unlocks)
  python run.py 2 --example                 # run day 2 on its example file(s), offline
  python run.py 2 -f -e -p b                # fetch, run examples, show only part b
  python run.py 5 --year 2025 -e            # work on a different year's puzzle

notes:
  Nothing is submitted unless --submit is given, and --submit requires --user,
  so an answer always goes to exactly one account.
  --year defaults to this year in December and to last year in other months.
  The J script is looked up as <year>/dayNN.ijs first, then dayNN.ijs in the
  project root.
  --fetch-example saves inputs/<year>/example<DD>.txt (and _2, _3 ... if the page
  has several) plus a .expected.json with the answers aocd scraped; it never
  overwrites without --overwrite. The scraper is heuristic: check the files
  against the puzzle text.
  --example runs the saved example files offline and prints PASS/FAIL against the
  expected answers; it can't be combined with --submit.
  Your J script still computes both parts; --part only filters what is shown.
  Accounts come from ~/.config/aocd/tokens.json; real inputs and examples are
  cached in inputs/<year>/.
"""

ap = argparse.ArgumentParser(
    description="Run AoC J solutions against your accounts' inputs.",
    epilog=EPILOG,
    formatter_class=argparse.RawDescriptionHelpFormatter,
)
ap.add_argument("day", type=int, help="puzzle day, e.g. 1")
ap.add_argument("-y", "--year", type=int, default=default_year(),
                help=f"event year (default: {default_year()})")
ap.add_argument("-u", "--user", help="run only this account (a name from tokens.json)")
ap.add_argument("-p", "--part", choices=["a", "b"], metavar="PART",
                help="show only this part's answer (a or b); default is both")
ap.add_argument("-s", "--submit", choices=["a", "b"], metavar="PART",
                help="after running, submit this part's answer (a or b); requires --user")
ap.add_argument("-e", "--example", action="store_true",
                help="run on the saved example file(s) instead of real inputs (offline, no submit)")
ap.add_argument("-f", "--fetch-example", action="store_true",
                help="scrape example input(s) and answers from the puzzle page into inputs/<year>/")
ap.add_argument("--overwrite", action="store_true",
                help="with --fetch-example, replace existing example files")
args = ap.parse_args()

if args.year < 2015:
    ap.error("--year must be 2015 or later (the first Advent of Code)")
if not 1 <= args.day <= 25:
    ap.error("day must be between 1 and 25")
if args.submit and not args.user:
    ap.error("--submit requires --user, so an answer goes to exactly one account")
if args.submit and args.part and args.submit != args.part:
    ap.error("--part and --submit name different parts; --submit already selects the part")
if (args.example or args.fetch_example) and args.submit:
    ap.error("example runs never submit; drop --submit")
if args.example and args.user and not args.fetch_example:
    ap.error("--user has no effect with --example alone (it is offline)")
if args.overwrite and not args.fetch_example:
    ap.error("--overwrite only makes sense with --fetch-example")
part = args.submit or args.part          # None means show both
day = args.day
year = args.year


def load_tokens():
    t = json.loads((Path.home() / ".config/aocd/tokens.json").read_text())
    if args.user:
        if args.user not in t:
            ap.error(f"unknown user {args.user!r}; known: {', '.join(t)}")
        t = {args.user: t[args.user]}
    return t


def year_dir():
    d = Path("inputs") / str(year)
    d.mkdir(parents=True, exist_ok=True)
    return d


def j_script():
    """Prefer <year>/dayNN.ijs, fall back to dayNN.ijs in the project root."""
    name = f"day{day:02d}.ijs"
    for p in (Path(str(year)) / name, Path(name)):
        if p.exists():
            return p
    sys.exit(f"no J script found: looked for {year}/{name} and {name}")


def answers(lines):
    """Map part letter -> answer, skipping unsolved placeholders ('0' or blank)."""
    return {p: v.strip() for p, v in zip("ab", lines) if v.strip() not in ("", "0")}


def run_j(path):
    env = {**os.environ, "AOC_INPUT": str(Path(path).resolve())}
    return subprocess.run(["jconsole", str(j_script())], env=env,
                          capture_output=True, text=True,
                          stdin=subprocess.DEVNULL, timeout=120)


def report(label, r, expected=None):
    """Print one result line; return {part: answer} or None if J failed."""
    if r.returncode != 0:
        print(f"{label:12} J FAILED:\n{r.stderr or r.stdout}")
        return None
    res = answers(r.stdout.splitlines())
    expected = expected or {}
    bits = []
    for p in "ab":
        if part and p != part:
            continue
        got, want = res.get(p), expected.get(p)
        if got is None and want is None:
            continue
        if got is None:
            bits.append(f"{p}: -- (expected {want})")
        elif want is None:
            bits.append(f"{p}: {got}")
        elif got == want:
            bits.append(f"{p}: {got} PASS")
        else:
            bits.append(f"{p}: {got} FAIL (expected {want})")
    print(f"{label:12}", "  ".join(bits) or f"(no {'part ' + part if part else 'answers'} yet)")
    return res


def example_files():
    return sorted(year_dir().glob(f"example{day:02d}*.txt"))


def fetch_examples():
    from aocd.models import Puzzle, User
    best = None                          # (account, examples, has_part_b)
    for name, tok in load_tokens().items():
        try:
            exs = list(Puzzle(year=year, day=day, user=User(tok)).examples)
        except Exception as e:
            print(f"{name:12} example fetch failed: {e}")
            continue
        has_b = any(getattr(e, "answer_b", None) for e in exs)
        if best is None or (has_b and not best[2]):
            best = (name, exs, has_b)
        if has_b:
            break
    if not best or not best[1]:
        sys.exit("no examples found (the parser may not recognise this puzzle); "
                 f"save one by hand as inputs/{year}/example{day:02d}.txt")
    name, exs, has_b = best
    exdir = year_dir()
    for i, ex in enumerate(exs, 1):
        stem = f"example{day:02d}" + ("" if i == 1 else f"_{i}")
        txt, js = exdir / f"{stem}.txt", exdir / f"{stem}.expected.json"
        if txt.exists() and not args.overwrite:
            print(f"{stem}: exists, skipped (use --overwrite)")
            continue
        data = getattr(ex, "input_data", None)
        if not data:
            print(f"{stem}: parser returned no input data, skipped")
            continue
        txt.write_text(data if data.endswith("\n") else data + "\n")
        exp = {p: str(getattr(ex, f"answer_{p}")) for p in "ab"
               if getattr(ex, f"answer_{p}", None)}
        js.write_text(json.dumps(exp))
        print(f"{stem}: saved ({len(data.splitlines())} lines; scraped answers {exp or 'none'})")
    if not has_b:
        print("note: no part b answer found; if you've unlocked part b, "
              "re-run with --overwrite (the cached page may be stale)")


results = {}

if args.fetch_example:
    fetch_examples()

if args.example:
    files = example_files()
    if not files:
        sys.exit(f"no example files for day {day}; run with --fetch-example or save "
                 f"inputs/{year}/example{day:02d}.txt by hand")
    for ex in files:
        js = ex.with_suffix(".expected.json")
        expected = json.loads(js.read_text()) if js.exists() else None
        report(ex.stem, run_j(ex), expected)
elif not args.fetch_example:
    tokens = load_tokens()
    out = year_dir()
    for name, tok in tokens.items():
        f = out / f"day{day:02d}.{name}.txt"
        if not f.exists():
            try:
                f.write_text(get_data(session=tok, day=day, year=year))
            except Exception as e:
                print(f"{name:12} FETCH FAILED: {e}")
                continue
        res = report(name, run_j(f))
        if res is not None:
            results[name] = res

    if args.submit:
        user = args.user
        ans = results.get(user, {}).get(args.submit)
        if not ans:
            sys.exit(f"no part {args.submit} answer for {user} yet; nothing submitted")
        print(f"submitting {args.submit} for {user} ({year} day {day}): {ans}")
        sys.stdout.flush()
        try:
            submit(ans, part=args.submit, day=day, year=year,
                   session=tokens[user], reopen=False)
        except Exception as e:
            sys.exit(f"submit failed: {e}")
        print(f"next part: https://adventofcode.com/{year}/day/{day}"
              if args.submit == "a" else f"day {day} complete")
