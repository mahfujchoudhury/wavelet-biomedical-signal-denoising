%% RUN_ALL_BENCHMARKS
% Unified evaluation pipeline for ECG, EEG, and EMG wavelet denoising.
% Compares db4, sym6, coif5, and bior4.4 at decomposition level 6 across
% all 10 records of each dataset and exports CSV + Excel result tables.

clear; clc;

srcDir = fileparts(mfilename('fullpath'));
addpath(srcDir);
addpath(fullfile(srcDir, 'utils'));

paths = get_project_paths();
if ~isfolder(paths.resultsDir)
    mkdir(paths.resultsDir);
end

wavelets = {'db4', 'sym6', 'coif5', 'bior4.4'};
decompositionLevel = 6;
showPlots = false; % Set to true to inspect waveform plots for every record

fprintf('Running Wavelet Denoising Benchmarks (Level %d)...\n\n', decompositionLevel);

% 1. ECG Evaluation
ecgResults = denoise_ecg(wavelets, decompositionLevel, showPlots);
writetable(ecgResults, fullfile(paths.resultsDir, 'ecg_performance.csv'));
writetable(ecgResults, fullfile(paths.resultsDir, 'ECG_Performance.xlsx'));
print_summary('ECG (MIT-BIH Arrhythmia)', ecgResults);

% 2. EEG Evaluation
eegResults = denoise_eeg(wavelets, decompositionLevel, showPlots);
writetable(eegResults, fullfile(paths.resultsDir, 'eeg_performance.csv'));
writetable(eegResults, fullfile(paths.resultsDir, 'EEG_Performance.xlsx'));
print_summary('EEG (PhysioNet Motor Movement/Imagery)', eegResults);

% 3. EMG Evaluation
emgResults = denoise_emg(wavelets, decompositionLevel, showPlots);
writetable(emgResults, fullfile(paths.resultsDir, 'emg_performance.csv'));
writetable(emgResults, fullfile(paths.resultsDir, 'EMG_Performance.xlsx'));
print_summary('EMG (PhysioNet GRABMyo)', emgResults);

fprintf('All results exported to: %s\n', paths.resultsDir);

function print_summary(label, tbl)
% PRINT_SUMMARY Print mean SNR, MSE, RMSE, and PRD grouped by wavelet.
    fprintf('=== %s ===\n', label);
    summaryTbl = groupsummary(tbl, 'Wavelet', 'mean', {'SNR', 'MSE', 'RMSE', 'PRD'});
    disp(summaryTbl);
end
