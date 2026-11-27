# Monte Carlo BER Simulation: BPSK, QPSK and 16-QAM over AWGN and Rayleigh Fading

A clean, validated MATLAB simulation of the **bit error rate (BER)** of Gray-coded BPSK, QPSK and 16-QAM over an **AWGN** channel and a **flat Rayleigh fading** channel. Every simulated curve is checked against its **exact closed-form theoretical expression**, with statistical confidence intervals.

- **Base MATLAB only.** No Communications Toolbox needed (tested on R2024b).
- **Reproducible.** Uses a fixed random seed.
- **Runs in about 1 minute** on a laptop and produces 4 figures at 300 dpi plus a CSV results table.

![BER comparison](figures/ber_comparison.png)

## Results

| Figure | What it shows |
|---|---|
| ![AWGN](figures/ber_awgn.png) | **AWGN channel.** BER falls off steeply (a "waterfall"). BPSK and QPSK give identical BER per bit; 16-QAM needs about 4 dB more Eb/N0. |
| ![Rayleigh](figures/ber_rayleigh.png) | **Rayleigh fading.** BER falls only about 10× per 10 dB (diversity order 1). Deep fades dominate the errors. |
| ![Constellation](figures/constellation_16qam.png) | **Received 16-QAM symbols at 12 dB.** AWGN gives compact clouds. Fading, even after equalisation, leaves heavy-tailed scatter from deep fades. |

**Eb/N0 needed for BER = 10⁻³:**

| Modulation | AWGN | Rayleigh | Fading penalty |
|---|---|---|---|
| BPSK / QPSK | 6.8 dB | 24.0 dB | **≈ 17 dB** |
| 16-QAM | 10.5 dB | 26.7 dB | **≈ 16 dB** |

This penalty is why practical wireless systems rely on diversity, MIMO and channel coding.

### Validation

Each Eb/N0 point runs until it has collected **1,000 bit errors** (capped at 5×10⁷ bits). That puts the 95% confidence half-width at about ±6%. The script compares every point with theory:

```
BPSK   AWGN      max deviation =  4.6 %, 10/10 points inside 95% CI
QPSK   AWGN      max deviation =  3.8 %, 10/10 points inside 95% CI
16QAM  AWGN      max deviation =  5.2 %, 14/14 points inside 95% CI
BPSK   Rayleigh  max deviation =  6.1 %, 15/16 points inside 95% CI
QPSK   Rayleigh  max deviation =  6.3 %, 15/16 points inside 95% CI
16QAM  Rayleigh  max deviation =  6.8 %, 15/16 points inside 95% CI
```

About 1 point in 20 falling just outside a 95% interval is what correct statistics predict.

## How to run

```matlab
cd matlab-ber-simulation
main_ber_simulation
```

The figures are saved to `figures/`, and every simulated and theoretical value is saved to `results/ber_results.csv`.

To change the study, edit the **Simulation parameters** block at the top of `main_ber_simulation.m`. It sets the Eb/N0 range, the error target, the bit cap and the random seed.

## Project structure

```
matlab-ber-simulation/
├── main_ber_simulation.m     % runs everything: simulation, validation, plots, CSV
├── functions/
│   ├── map_bits.m            % Gray-coded BPSK / QPSK / 16-QAM mapper (Es = 1)
│   ├── demap_symbols.m       % hard-decision ML demapper
│   ├── simulate_ber.m        % block-wise Monte Carlo engine with stopping rule
│   └── ber_theory.m          % exact closed-form BER for AWGN and Rayleigh
├── figures/                  % 300-dpi PNG output
└── results/ber_results.csv   % full numeric results
```

## Method

**System model.** Symbols have unit average energy (Es = 1), so Eb = 1/k for k bits per symbol. The complex noise has variance N0 = Eb / (Eb/N0).

- AWGN: `y = x + n`
- Rayleigh: `y = h·x + n`, with `h ~ CN(0, 1)` independent for each symbol (fast flat fading). The receiver knows h perfectly and equalises with `y/h`.

**Detection.** Hard-decision minimum-distance detection, done as per-axis thresholds. For square Gray-coded constellations this is exactly maximum-likelihood.

**Theory.** Both are exact, with no high-SNR approximation. Here γ = Eb/N0 and Q(x) = ½·erfc(x/√2).

| | AWGN | Rayleigh (average over exponential SNR) |
|---|---|---|
| BPSK / QPSK | Q(√(2γ)) | ½(1 − √(γ/(1+γ))) |
| 16-QAM | ¼[3Q(√(0.8γ)) + 2Q(3√(0.8γ)) − Q(5√(0.8γ))] | Each Q(√(cγ)) term replaced by ½(1 − √(cγ/(2+cγ))) |

## Possible extensions

M-PSK and 64/256-QAM · Rician and Nakagami-m fading · MRC/EGC receive diversity and Alamouti STBC · OFDM with a multipath channel · imperfect channel estimation · convolutional and LDPC coding gain.

---

**Author:** Ahmed Shabbir Choudhary, Electrical Engineering, NUST. Published researcher in wireless networks (*Ad Hoc Networks*, Elsevier, 2026, [doi:10.1016/j.adhoc.2026.104307](https://doi.org/10.1016/j.adhoc.2026.104307)).

**Need a custom MATLAB simulation, a communication-system model or figures ready for publication?** I take freelance projects. Contact me through [LinkedIn](https://www.linkedin.com/in/choudharyahmedshabbir).
