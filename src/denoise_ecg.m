function results = denoise_ecg(wavelets, level, showPlots)
% DENOISE_ECG Wavelet denoising and quantitative evaluation for ECG signals.
%   results = DENOISE_ECG() runs the 4-wavelet benchmark ({'db4','sym6',
%   'coif5','bior4.4'}) at decomposition level 6 on MIT-BIH records 100-109
%   with comparison plots enabled.
%
%   results = DENOISE_ECG(wavelets, level, showPlots) customizes:
%     wavelets  - Wavelet name or cell array (default: {'db4','sym6','coif5','bior4.4'})
%     level     - DWT decomposition level (default: 6)
%     showPlots - Logical flag to display waveform comparisons (default: true)

    addpath(fullfile(fileparts(mfilename('fullpath')), 'utils'));
    paths = get_project_paths();

    if nargin < 1 || isempty(wavelets)
        wavelets = {'db4', 'sym6', 'coif5', 'bior4.4'};
    elseif ischar(wavelets) || isstring(wavelets)
        wavelets = cellstr(wavelets);
    end
    if nargin < 2 || isempty(level)
        level = 6;
    end
    if nargin < 3 || isempty(showPlots)
        showPlots = true;
    end

    recordNumbers = {'100', '101', '102', '103', '104', ...
                     '105', '106', '107', '108', '109'};
    fs = 360;
    plotSeconds = 3;

    Record = {};
    Lead = {};
    Wavelet = {};
    SNR = [];
    MSE = [];
    RMSE = [];
    PRD = [];

    for i = 1:numel(recordNumbers)
        csvPath = fullfile(paths.ecgDir, [recordNumbers{i}, '.csv']);
        if ~isfile(csvPath)
            error('denoise_ecg:MissingDataset', ...
                'ECG file not found: %s\nSee data/README.md for dataset download instructions.', csvPath);
        end

        tbl = readtable(csvPath);
        [ecgSignal, leadName] = extract_ecg_lead(tbl);
        nSamplesPlot = min(plotSeconds * fs, numel(ecgSignal));
        t = (0:nSamplesPlot - 1) / fs;

        for j = 1:numel(wavelets)
            wName = wavelets{j};
            ecgDenoised = wdenoise(ecgSignal, level, 'Wavelet', wName);

            [snrVal, mseVal, rmseVal, prdVal] = compute_denoising_metrics(ecgSignal, ecgDenoised);

            Record{end + 1, 1} = recordNumbers{i}; %#ok<AGROW>
            Lead{end + 1, 1} = leadName; %#ok<AGROW>
            Wavelet{end + 1, 1} = wName; %#ok<AGROW>
            SNR(end + 1, 1) = snrVal; %#ok<AGROW>
            MSE(end + 1, 1) = mseVal; %#ok<AGROW>
            RMSE(end + 1, 1) = rmseVal; %#ok<AGROW>
            PRD(end + 1, 1) = prdVal; %#ok<AGROW>

            if showPlots
                figTitle = sprintf('ECG Record %s (%s) - %s', recordNumbers{i}, leadName, wName);
                origTitle = sprintf('Original ECG - Record %s (%s)', recordNumbers{i}, leadName);
                denTitle = sprintf('Wavelet Denoised (%s, Level %d) - Record %s (%s)', ...
                    wName, level, recordNumbers{i}, leadName);
                plot_signal_comparison(t, ecgSignal(1:nSamplesPlot), ecgDenoised(1:nSamplesPlot), ...
                    figTitle, origTitle, denTitle);
            end
        end
    end

    results = table(Record, Lead, Wavelet, SNR, MSE, RMSE, PRD);
end

function [ecgSignal, leadName] = extract_ecg_lead(tbl)
% EXTRACT_ECG_LEAD Select MLII lead when available, otherwise fallback to V5.
    vars = tbl.Properties.VariableNames;
    if ismember('x_MLII_', vars)
        ecgSignal = tbl.x_MLII_;
        leadName = 'MLII';
    elseif ismember('MLII', vars)
        ecgSignal = tbl.MLII;
        leadName = 'MLII';
    elseif ismember('x_V5_', vars)
        ecgSignal = tbl.x_V5_;
        leadName = 'V5';
    elseif ismember('V5', vars)
        ecgSignal = tbl.V5;
        leadName = 'V5';
    else
        error('denoise_ecg:LeadNotFound', 'Neither MLII nor V5 lead found in CSV columns.');
    end
    ecgSignal = double(ecgSignal(:));
end
