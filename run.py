import argparse, json, os, subprocess, sys
from pathlib import Path
from aocd import get_data, submit

YEAR = 2026

EPILOG = """\
usage examples:
  python run.py 1                           # run all accounts, show both parts
  python run.py 1 --part b                  # run all accounts, show only part b
  python run.py 1 --user github             # run just one account, no submission
  python run.py 1 -u github -p a            # one account, show only part a
  python run.py 1 --user github --submit b  # run it, then submit part b for github only
  python run.py 1 -u google -s b            # short forms
  python run.py 2 --example                 # run day 2 on inputs/example02.txt (offline)
  python run.py 2 -e -p b                   # example input, show only part b

notes:
  Nothing is submitted unless --submit is given, and --submit requires --user,
  so an answer always goes to exactly one account.
  --submit PART also selects that part for display, so you don't need --part with it.
  --example reads inputs/example<DD>.txt (e.g. example02.txt); it makes no network
  requests, needs no tokens, and cannot be combined with --user or --submit.
  Your J script still computes both parts; --part only filters what is shown.
  Accounts come from ~/.config/aocd/tokens.json; inputs are cached in inputs/<year>/.
"""

ap = argparse.ArgumentParser(
    description="Run AoC J solutions against your accounts' inputs.",
    epilog=EPILOG,
    formatter_class=argparse.RawDescriptionHelpFormatter,
)
ap.add_argument("day", type=int, help="puzzle day, e.g. 1")
ap.add_argument("-u", "--user", help="run only this account (a name from tokens.json)")
ap.add_argument("-p", "--part", choices=["a", "b"], metavar="PART",
                help="show only this part's answer (a or b); default is both")
ap.add_argument("-s", "--submit", choices=["a", "b"], metavar="PART",
                help="after running, submit this part's answer (a or b); requires --user")
ap.add_argument("-e", "--example", action="store_true",
                help="run on inputs/example<DD>.txt instead of real inputs (offline, no submit)")
args = ap.parse_args()

if args.example and (args.submit or args.user):
    ap.error("--example runs offline on the example file; drop --user/--submit")
if args.submit and not args.user:
    ap.error("--submit requires --user, so an answer goes to exactly one account")
if args.submit and args.part and args.submit != args.part:
    ap.error("--part and --submit name different parts; --submit already selects the part")
part = args.submit or args.part          # None means show both
day = args.day

def answers(lines):
    """Map part letter -> answer, skipping unsolved placeholders ('0' or blank)."""
    return {p: v.strip() for p, v in zip("ab", lines) if v.strip() not in ("", "0")}

def run_j(path):
    env = {**os.environ, "AOC_INPUT": str(Path(path).resolve())}
    return subprocess.run(["jconsole", f"day{day:02d}.ijs"], env=env,
                          capture_output=True, text=True,
                          stdin=subprocess.DEVNULL, timeout=120)

def report(label, r):
    """Print one result line; return {part: answer} or None if J failed."""
    if r.returncode != 0:
        print(f"{label:8} J FAILED:\n{r.stderr or r.stdout}")
        return None
    res = answers(r.stdout.splitlines())
    shown = {p: a for p, a in res.items() if not part or p == part}
    text = "  ".join(f"{p}: {a}" for p, a in shown.items())
    print(f"{label:8}", text or f"(no {'part ' + part if part else 'answers'} yet)")
    return res

results = {}

if args.example:
    ex = Path("inputs") / f"example{day:02d}.txt"
    if not ex.exists():
        sys.exit(f"missing {ex}; save the puzzle's example input there")
    report("example", run_j(ex))
else:
    tokens = json.loads((Path.home() / ".config/aocd/tokens.json").read_text())
    if args.user:
        if args.user not in tokens:
            ap.error(f"unknown user {args.user!r}; known: {', '.join(tokens)}")
        tokens = {args.user: tokens[args.user]}

    out = Path("inputs") / str(YEAR); out.mkdir(parents=True, exist_ok=True)
    for name, tok in tokens.items():
        f = out / f"day{day:02d}.{name}.txt"
        if not f.exists():
            try:
                f.write_text(get_data(session=tok, day=day, year=YEAR))
            except Exception as e:
                print(f"{name:8} FETCH FAILED: {e}"); continue
        res = report(name, run_j(f))
        if res is not None:
            results[name] = res

    if args.submit:
        user = args.user
        ans = results.get(user, {}).get(args.submit)
        if not ans:
            sys.exit(f"no part {args.submit} answer for {user} yet; nothing submitted")
        print(f"submitting {args.submit} for {user}: {ans}")
        sys.stdout.flush()
        try:
            submit(ans, part=args.submit, day=day, year=YEAR,
                   session=tokens[user], reopen=False)
        except Exception as e:
            sys.exit(f"submit failed: {e}")
        print(f"next part: https://adventofcode.com/{YEAR}/day/{day}"
              if args.submit == "a" else f"day {day} complete")