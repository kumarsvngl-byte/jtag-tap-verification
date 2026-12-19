# Cocotb result analysis — step by step (JTAG TAP paper)

Verified 2026-12-19 in this repo. Follow top to bottom; each step
tells you **what to run** and **what "good" looks like**.

## Step 0 — enter the repo and clean

```bash
cd ~/ai_verification_agent/separate_repos/jtag-tap-verification
make clean
```

## Step 1 — run all 5 protocol tests (pass/fail check)

```bash
make
```

Expect at the end:
```
** TESTS=5 PASS=5 FAIL=0 SKIP=0 **
```
If a test fails, scroll up for its `AssertionError:` line — that
names the exact check (state mismatch / IDCODE / BYPASS / SAMPLE).

## Step 2 — run ONE test at a time (isolate failures)

```bash
COCOTB_TEST_FILTER=test_jtag_full_idcode_and_capture_ir make
COCOTB_TEST_FILTER=test_jtag_full_state_coverage make
COCOTB_TEST_FILTER=test_jtag_full_bypass_latency make
COCOTB_TEST_FILTER=test_jtag_full_sample_extest make
COCOTB_TEST_FILTER=test_jtag_full_tlr_reachability make
```

Expect `TESTS=1 PASS=1`. Tip: after a FILTER run, `make clean`
before a full `make` (stale sim_build can hide flag changes).

## Step 3 — read the JUnit results file

```bash
cat results.xml
```

Each `<testcase>` has `classname="test_jtag_full"` and a `time`;
failures contain `<failure message="...">`. Quick count:
```bash
grep -c '<testcase' results.xml        # should be 5
grep -c '<failure' results.xml         # should be 0
```

## Step 4 — capture waveforms (visual proof)

```bash
make waveforms
```
This runs the suite with `WAVES=1`, converts FST→VCD, and runs the
analyzer. Outputs to inspect:
- `sim_build/dfx_jtag_soc.fst` / `waves.vcd` — raw capture
- `results/waveform_summary.json` — measured metrics
- `figs/waveform_states.pdf` — state dwell histogram
- `figs/waveform_idcode_window.pdf` — TCK/TMS/TDI/TDO/state trace

Open visually (needs display):
```bash
gtkwave waves.vcd &
```
In GTKWave: drag `dfx_jtag_soc.tck/tms/tdi/tdo` and
`dfx_jtag_soc.u_jtag_full.state` into the wave pane, zoom to a
SHIFT-DR window, and confirm TDO changes only after falling TCK.

## Step 5 — read the measured numbers

```bash
cat results/waveform_summary.json
cat results/jtag_metrics_summary.json
python3 jtag_protocol_metrics.py     # same as: make metrics
```

Key numbers to sanity-check (current baselines):
- `tck_cycles = 237`, median period 20000 (units are ps in VCD:
  20000 ps = 20 ns), min 11001 (Timer scheduling jitter)
- `states_visited = 16`, dwell: SHIFTDR 62, TLR 38, SHIFTIR 34…
- `tdo_known_fraction_after_falling = 1.0` (no X after falling edge)
- `sequence_transition_coverage_pct = 62.5` (20/32 transitions)

## Step 6 — change ONE thing and re-measure

Safe experiments that improve/extend results (pick one, re-run
Steps 1+4, compare the JSON):

1. **Add a transition-coverage test:** cover a missing transition
   (e.g. EXIT2-DR→SHIFT-DR resume already partially covered; try
   PAUSE-IR hold for 5 cycles). Goal: coverage % ↑ from 62.5%.
2. **IDCODE fields:** change `IDCODE_MANID` in `jtag_tap_full.v`
   (e.g. `11'h001`) and update `EXP_*` in `test_jtag_full.py`;
   verify Step 2 IDCODE test still passes with new fields.
3. **BSR width:** instantiate `.BSR_WIDTH(16)` in `dfx_jtag_soc.v`
   (test vectors in `test_jtag_full.py` use 8 bits — update them);
   re-measure dwell/coverage.
4. **TCK frequency:** change `TCK_HALF_NS` in
   `dfx_tb/agents/jtag_full_agent.py` (10→5) and confirm results
   JSON period halves with identical pass count.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `ModuleNotFoundError: cocotb_tb` | run from repo root; PYTHONPATH is set by Makefile |
| Old results after editing RTL | `make clean` first (see Step 2 tip) |
| `fst2vcd: command not found` | `sudo apt install gtkwave` |
| Waveform trace flat/constant | you filtered to one test; run full `make waveforms` |
| `tectonic: command not found` | paper build only; tests don't need it |

## Where results go next

Improved numbers → update `main.tex` tables (dwell/coverage/IDCODE)
→ `tectonic main.tex` → commit (PDFs stay local; sources to GitHub).
