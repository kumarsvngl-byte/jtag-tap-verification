# Agentic Verification of a Full IEEE 1149.1 TAP and Boundary-Scan Register

**Authors:** Sandeep Kumar Vangala (SmartSoC Solutions Pvt. Ltd., Bengaluru) ·
Karanam Uma Rani, Geethu K. S., M. Santosh Kumar (ECE, Malla Reddy (MR)
Deemed to be University)

Upgrades a 3-state stub TAP to a standard-faithful **16-state IEEE 1149.1
TAP controller** with instruction register (IDCODE/BYPASS/SAMPLE/EXTEST),
32-bit IDCODE register, 1-bit bypass register, and 8-bit boundary-scan
register — verified by a model-checking cocotb agent that asserts the
RTL state equals a Python FSM model on **every TCK cycle**.

Paper: `main.tex` (IEEE conference format; build PDF locally — PDFs are
not published to GitHub). Code/data: this repository, MIT (manuscript CC BY 4.0).

## Contents

- `jtag_tap_full.v` — 16-state TAP + IR/DR/BSR RTL
- `dfx_jtag_soc.v` — SoC wrapper exposing boundary pins
- `jtag_full_agent.py` — cocotb driver with 16-state Python model
- `test_jtag_full.py` — 5 protocol tests (state tour, IDCODE, BYPASS, SAMPLE/EXTEST, TLR reachability)
- `jtag_protocol_metrics.py` — BFS shortest TMS paths, coverage, cycle counts
- `architecture.svg`, `pipeline.svg`, `figs/` — paper figures
- `results/jtag_metrics_summary.json` — measured protocol metrics

## Environment

```bash
sudo apt-get install -y iverilog
python3 -m venv .venv && source .venv/bin/activate
pip install cocotb==2.0.1   # see also ../requirements.txt in parent work
```

## Run

```bash
make            # 5 protocol tests (all PASS)
make metrics    # regenerates results/jtag_metrics_summary.json
tectonic main.tex
```

## Results

- **5/5 protocol tests pass**; 16/16 TAP states visited incl. Pause entry/resume
- Capture-IR pattern `11101` (…01); IDCODE `0x01234567` readback exact
- BYPASS 1-bit latency verified (0xA5 → 0x4A model); SAMPLE captures PI, EXTEST drives PO
- 5×TMS=1 reaches Test-Logic-Reset from Pause-DR; shortest paths e.g. Shift-DR=3 cycles

Integrated also in the main repository:
https://github.com/kumarsvngl-byte/soc-dfx-agentic-ai (`make jtagfull`).
