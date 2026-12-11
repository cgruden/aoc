import json, os, subprocess, sys
from pathlib import Path
from aocd import get_data, submit

YEAR = 2026
day = int(sys.argv[1])
submit_part = sys.argv[2] if len(sys.argv) > 2 else None   # "a" or "b"
submit_user = sys.argv[3] if len(sys.argv) > 3 else None   # account name

tokens = json.loads((Path.home() / ".config/aocd/tokens.json").read_text())
out = Path("inputs") / f"{YEAR}"; out.mkdir(parents=True, exist_ok=True)
results = {}

for name, tok in tokens.items():
    f = out / f"day{day:02d}.{name}.txt"
    if not f.exists():
        try:
            f.write_text(get_data(session=tok, day=day, year=YEAR))
        except Exception as e:
            print(f"{name:8} FETCH FAILED: {e}"); continue
    env = {**os.environ, "AOC_INPUT": str(f.resolve())}
    r = subprocess.run(["jconsole", f"day{day:02d}.ijs"], env=env,
                       capture_output=True, text=True, stdin=subprocess.DEVNULL, timeout=120)
    results[name] = r.stdout.split("\n")[:2] if r.returncode == 0 else r.stderr
    print(f"{name:8}", results[name])

if submit_part:
    if submit_user not in results:
        sys.exit(f"usage: run.py DAY a|b ACCOUNT  (known: {', '.join(results)})")
    ans = results[submit_user][0 if submit_part == "a" else 1].strip()
    if not ans or ans == "0":
        sys.exit(f"refusing to submit placeholder answer {ans!r}")
    print(f"submitting {submit_part} for {submit_user}: {ans}")
    sys.stdout.flush()
    try:
        submit(ans, part=submit_part, day=day, year=YEAR,
               session=tokens[submit_user], reopen=False)
    except Exception as e:
        sys.exit(f"submit failed: {e}")
    print(f"next part: https://adventofcode.com/{YEAR}/day/{day}")