<div align="center">

# Wavelet-Based Denoising of Biomedical Signals (ECG, EEG & EMG)

**Discrete Wavelet Transform (DWT) preprocessing and multi-family quantitative benchmarking in MATLAB**

[![MATLAB](https://img.shields.io/badge/MATLAB-R2026a-0076A8?logo=mathworks&logoColor=white)](https://www.mathworks.com/products/wavelet.html)
[![Signals](https://img.shields.io/badge/Signals-ECG%20%7C%20EEG%20%7C%20EMG-2E8B57)](#datasets)
[![Institution](https://img.shields.io/badge/IIIT%20Bhagalpur-AICTE%20Internship-1F4E79)](docs/AICTE_Internship_Report.pdf)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

</div>

---

## Overview

Biomedical signals—**Electrocardiogram (ECG)**, **Electroencephalogram (EEG)**, and **Electromyogram (EMG)**—are inherently non-stationary and frequently corrupted by baseline wander, power-line interference ($50/60\text{ Hz}$), motion artifacts, muscle crosstalk, and instrumentation noise. Classical linear filters often struggle to suppress broadband noise without distorting sharp diagnostic morphologies such as the ECG QRS complex.

This project was completed as part of the **AICTE Internship Programme** (July 2026) at the **Department of Electronics and Communication Engineering, Indian Institute of Information Technology (IIIT) Bhagalpur**, under the supervision of **Dr. Chandan Kumar Jha**. It implements and systematically benchmarks **Discrete Wavelet Transform (DWT)** denoising across **30 real physiological recordings** (10 ECG, 10 EEG, 10 EMG) using MATLAB's Wavelet Toolbox.

### Key Findings

* After initial exploration across 12 wavelet candidates (`db3`–`db5`, `sym4`–`sym6`, `coif2`–`coif5`, `bior4.4`–`bior6.8`), four representative wavelets—**`db4`**, **`sym6`**, **`coif5`**, and **`bior4.4`**—were benchmarked at **decomposition level 6** using automatic soft thresholding (`wdenoise`).
* **`coif5` (Coiflets)** achieved the **best overall denoising performance across all three biomedical modalities**, yielding the highest Signal-to-Noise Ratio (SNR) and lowest reconstruction error (MSE, RMSE, PRD):
  * **ECG (MIT-BIH):** `60.3988 dB` SNR | `0.8810` MSE | `0.9371` RMSE | `0.0956%` PRD
  * **EEG (Motor Movement/Imagery):** `10.6875 dB` SNR | `550.3540` MSE | `18.0590` RMSE | `40.0648%` PRD
  * **EMG (GRABMyo):** `28.1635 dB` SNR | `119,823.8026` MSE | `332.5300` RMSE | `4.2276%` PRD

---

## Methodology

### 1. Multiresolution Wavelet Denoising Pipeline

1. **Signal Acquisition & Channel Extraction:** Import raw physiological recordings and extract target diagnostic leads/channels (`MLII`/`V5` for ECG, `C3` for EEG, `F1` for EMG).
2. **DWT Decomposition (Level 6):** Pass the signal through complementary low-pass and high-pass filter banks with downsampling to obtain approximation ($A_j$) and detail ($D_j$) coefficients.
3. **Coefficient Thresholding:** Suppress high-frequency noise components in the detail subbands using automatic soft thresholding via MATLAB's `wdenoise()`.
4. **Signal Reconstruction & Evaluation:** Reconstruct the denoised waveform via Inverse DWT (IDWT) and compare it visually and quantitatively against the original signal.

<p align="center">
  <img src="docs/images/multiresolution_decomposition_tree.png" alt="Multiresolution Wavelet Decomposition Tree" width="820">
</p>

### 2. Evaluation Metrics

Denoising performance is quantified across all records using four standard signal-processing metrics comparing the original signal $x(i)$ and denoised signal $\hat{x}(i)$ of length $N$:

$$\text{SNR (dB)} = 10 \log_{10}\left(\frac{\sum_{i=1}^{N} x(i)^2}{\sum_{i=1}^{N} (x(i) - \hat{x}(i))^2}\right) \qquad \text{MSE} = \frac{1}{N}\sum_{i=1}^{N}\left(x(i) - \hat{x}(i)\right)^2$$

$$\text{RMSE} = \sqrt{\text{MSE}} \qquad \text{PRD (\%)} = 100 \sqrt{\frac{\sum_{i=1}^{N}(x(i) - \hat{x}(i))^2}{\sum_{i=1}^{N} x(i)^2}}$$

> **Interpretation:** Higher **SNR** and lower **MSE**, **RMSE**, and **PRD** indicate stronger noise suppression with better preservation of physiological waveform morphology.

---

## Datasets

All experiments use publicly available PhysioNet / Kaggle benchmark datasets (10 records per modality):

| Signal | Dataset | Source / DOI | Sampling Rate | Channel / Lead | Records Evaluated |
| :--- | :--- | :--- | :---: | :---: | :--- |
| **ECG** | MIT-BIH Arrhythmia Database | [PhysioNet (`10.13026/C2F305`)](https://doi.org/10.13026/C2F305) / [Kaggle CSV](https://www.kaggle.com/datasets/mondejar/mitbih-database) | `360 Hz` | `MLII` (fallback `V5`) | `100` – `109` (10 records) |
| **EEG** | EEG Motor Movement/Imagery | [PhysioNet (`10.13026/C28G6P`)](https://doi.org/10.13026/C28G6P) | `160 Hz` | `C3` | `S001R01` – `S010R01` (10 subjects) |
| **EMG** | GRABMyo Dataset | [PhysioNet (`10.13026/89dm-f662`)](https://doi.org/10.13026/89dm-f662) | `2048 Hz` | `F1` (Ch. 1 of 32) | `session1_participant10` – `19` (10 participants) |

Raw datasets (~490 MB) are excluded from the repository via `.gitignore`. See [`data/README.md`](data/README.md) for download and folder placement instructions.

---

## Visual Results

### Original vs. Wavelet Denoised Waveforms (`coif5`, Level 6)

| ECG (`Record 100 - MLII`) | EEG (`Subject 1 - C3`) |
| :---: | :---: |
| ![ECG Denoising Comparison](docs/images/ecg_denoising_comparison.png) | ![EEG Denoising Comparison](docs/images/eeg_denoising_comparison.png) |

<p align="center">
  <img src="docs/images/emg_denoising_comparison.png" alt="EMG Denoising Comparison" width="540">
</p>

### Multi-Wavelet Quantitative Comparison (`db4`, `sym6`, `coif5`, `bior4.4`)

<table>
  <tr>
    <td align="center"><b>Signal-to-Noise Ratio (SNR)</b><br><img src="docs/images/comparison_snr.png" alt="SNR Comparison"></td>
    <td align="center"><b>Mean Squared Error (MSE)</b><br><img src="docs/images/comparison_mse.png" alt="MSE Comparison"></td>
  </tr>
  <tr>
    <td align="center"><b>Root Mean Squared Error (RMSE)</b><br><img src="docs/images/comparison_rmse.png" alt="RMSE Comparison"></td>
    <td align="center"><b>Percentage Root Mean Square Difference (PRD)</b><br><img src="docs/images/comparison_prd.png" alt="PRD Comparison"></td>
  </tr>
</table>

---

## Quantitative Benchmark Results

Mean metrics averaged across all 10 recordings per modality (full per-record breakdowns are available as searchable CSVs and Excel sheets in [`results/`](results/)):

### ECG Denoising Summary ([Full CSV](results/ecg_performance.csv))

| Wavelet | Mean SNR (dB) ↑ | Mean MSE ↓ | Mean RMSE ↓ | Mean PRD (%) ↓ |
| :--- | :---: | :---: | :---: | :---: |
| `db4` | 59.2633 | 1.1548 | 1.0704 | 0.1092 |
| `sym6` | 59.8767 | 0.9974 | 0.9961 | 0.1017 |
| **`coif5`** | **60.3988** | **0.8810** | **0.9371** | **0.0956** |
| `bior4.4` | 59.6433 | 1.0537 | 1.0235 | 0.1044 |

### EEG Denoising Summary ([Full CSV](results/eeg_performance.csv))

| Wavelet | Mean SNR (dB) ↑ | Mean MSE ↓ | Mean RMSE ↓ | Mean PRD (%) ↓ |
| :--- | :---: | :---: | :---: | :---: |
| `db4` | 10.4962 | 552.8870 | 18.2338 | 40.4105 |
| `sym6` | 10.6020 | 551.0565 | 18.1343 | 40.2276 |
| **`coif5`** | **10.6875** | **550.3540** | **18.0590** | **40.0648** |
| `bior4.4` | 10.5235 | 560.0090 | 18.2829 | 40.5023 |

### EMG Denoising Summary ([Full CSV](results/emg_performance.csv))

| Wavelet | Mean SNR (dB) ↑ | Mean MSE ↓ | Mean RMSE ↓ | Mean PRD (%) ↓ |
| :--- | :---: | :---: | :---: | :---: |
| `db4` | 24.3787 | 276862.8231 | 510.5772 | 6.4472 |
| `sym6` | 26.1817 | 184235.7909 | 415.3779 | 5.2613 |
| **`coif5`** | **28.1635** | **119823.8026** | **332.5300** | **4.2276** |
| `bior4.4` | 25.7950 | 201250.5924 | 434.3285 | 5.4943 |

---

## Repository Structure

```text
wavelet-biomedical-signal-denoising/
├── README.md                              # Project overview, methodology, and benchmark results
├── LICENSE                                # MIT License
├── .gitignore                             # Excludes large raw datasets and MATLAB temp files
├── data/
│   ├── README.md                          # Dataset sources, DOIs, and expected directory layout
│   ├── ecg/                               # Place MIT-BIH 100.csv - 109.csv here
│   ├── eeg/                               # Place PhysioNet S001R01.edf - S010R01.edf here
│   └── emg/                               # Place GRABMyo session1_participant10.dat - 19.dat here
├── src/
│   ├── run_all_benchmarks.m               # Unified benchmark runner & CSV/XLSX exporter
│   ├── denoise_ecg.m                      # Parameterized ECG denoising & evaluation
│   ├── denoise_eeg.m                      # Parameterized EEG denoising & evaluation
│   ├── denoise_emg.m                      # Parameterized EMG denoising & evaluation
│   └── utils/
│       ├── compute_denoising_metrics.m    # Shared SNR, MSE, RMSE, PRD calculator
│       ├── get_project_paths.m            # OS-independent relative path resolver
│       └── plot_signal_comparison.m       # Shared raw vs. denoised plotting helper
├── results/
│   ├── ecg_performance.csv                # ECG metrics (40 evaluations, CSV)
│   ├── eeg_performance.csv                # EEG metrics (40 evaluations, CSV)
│   ├── emg_performance.csv                # EMG metrics (40 evaluations, CSV)
│   ├── ECG_Performance.xlsx               # ECG metrics (Excel workbook)
│   ├── EEG_Performance.xlsx               # EEG metrics (Excel workbook)
│   └── EMG_Performance.xlsx               # EMG metrics (Excel workbook)
└── docs/
    ├── AICTE_Internship_Report.pdf        # Complete 48-page IIIT Bhagalpur internship report
    └── images/                            # Extracted waveform & comparison figures
```

---

## Getting Started

### Prerequisites

* **MATLAB R2026a** (or compatible recent release with `edfread` support)
* **Wavelet Toolbox** (`wdenoise`)

### Running the Code

1. **Clone the repository:**
   ```bash
   git clone https://github.com/<your-username>/wavelet-biomedical-signal-denoising.git
   cd wavelet-biomedical-signal-denoising
   ```

2. **Download the datasets** following [`data/README.md`](data/README.md) and place them into `data/ecg/`, `data/eeg/`, and `data/emg/`.

3. **Run the unified benchmark in MATLAB:**
   ```matlab
   run('src/run_all_benchmarks.m')
   ```

4. **Or run individual modalities with custom wavelets and plots:**
   ```matlab
   addpath('src');

   % Plot ECG denoising using Coiflets-5 at decomposition level 6
   ecgTbl = denoise_ecg('coif5', 6, true);

   % Compare multiple wavelets on EEG without opening figure windows
   eegTbl = denoise_eeg({'db4', 'sym6', 'coif5', 'bior4.4'}, 6, false);

   % Evaluate EMG denoising with db4
   emgTbl = denoise_emg('db4', 6, true);
   ```

---

## Documentation

The complete 48-page project report—covering literature survey, biomedical signal physics, wavelet transform theory, MATLAB implementation, per-record metrics, and future scope—is available in [`docs/AICTE_Internship_Report.pdf`](docs/AICTE_Internship_Report.pdf).

---

## Author & Acknowledgements

* **Author:** Mahfuj Ahmed Choudhury — B.Tech Student, Jamia Millia Islamia, New Delhi
* **Supervisor:** Dr. Chandan Kumar Jha — Assistant Professor, Department of Electronics and Communication Engineering, **IIIT Bhagalpur**
* **Institution:** Department of ECE, **Indian Institute of Information Technology (IIIT) Bhagalpur** (AICTE Internship Programme, July 2026)

Special thanks to **Dr. Sanjay Kumar** (Head, Dept. of ECE) and **Prof. Madhusudan Singh** (Director, IIIT Bhagalpur) for their support and academic guidance.

---

## License

This project is licensed under the **MIT License** — see [`LICENSE`](LICENSE) for details.
