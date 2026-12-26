# Biomedical Signal Datasets

Raw biomedical recordings (~490 MB total) are excluded from Git version control to keep the repository lightweight. Download each dataset from its official PhysioNet or Kaggle source and place the files into the folders below.

---

## 1. ECG — MIT-BIH Arrhythmia Database (`data/ecg/`)

* **Source (Kaggle CSV format used in code):** [MIT-BIH Arrhythmia Database on Kaggle](https://www.kaggle.com/datasets/mondejar/mitbih-database)
* **Original PhysioNet Source:** [MIT-BIH Arrhythmia Database (DOI: `10.13026/C2F305`)](https://doi.org/10.13026/C2F305)
* **Sampling Frequency:** `360 Hz`
* **Records Evaluated:** `100.csv` through `109.csv` (10 records; `MLII` lead used where present, `V5` fallback for records `102` and `104`)

Expected layout:
```text
data/ecg/
├── 100.csv
├── 101.csv
├── ...
└── 109.csv
```

---

## 2. EEG — EEG Motor Movement/Imagery Dataset (`data/eeg/`)

* **Source (PhysioNet):** [EEG Motor Movement/Imagery Dataset (DOI: `10.13026/C28G6P`)](https://doi.org/10.13026/C28G6P)
* **Sampling Frequency:** `160 Hz`
* **Channel Evaluated:** `C3` (baseline eyes-open run `R01`)
* **Records Evaluated:** `S001R01.edf` through `S010R01.edf` (10 subjects)

Expected layout:
```text
data/eeg/
├── S001R01.edf
├── S002R01.edf
├── ...
└── S010R01.edf
```

---

## 3. EMG — GRABMyo Dataset (`data/emg/`)

* **Source (PhysioNet):** [Gesture Recognition and Biometrics ElectroMyogram — GRABMyo (DOI: `10.13026/89dm-f662`)](https://doi.org/10.13026/89dm-f662)
* **Sampling Frequency:** `2048 Hz` (`32` channels, `int16` binary `.dat`)
* **Channel Evaluated:** Channel 1 (`F1`)
* **Records Evaluated:** `session1_participant10.dat` through `session1_participant19.dat` (10 participants, gesture 1 trial 1)

Expected layout:
```text
data/emg/
├── session1_participant10.dat
├── session1_participant11.dat
├── ...
└── session1_participant19.dat
```
