function results = denoise_eeg(wavelets, level, showPlots)
% DENOISE_EEG Wavelet denoising and quantitative evaluation for EEG signals.
%   results = DENOISE_EEG() runs the 4-wavelet benchmark ({'db4','sym6',
%   'coif5','bior4.4'}) at decomposition level 6 on PhysioNet EEG EDF records
%   in data/eeg/ (channel C3, Fs = 160 Hz) with comparison plots enabled.
%
%   results = DENOISE_EEG(wavelets, level, showPlots) customizes:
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

    files = dir(fullfile(paths.eegDir, '*.edf'));
    if isempty(files)
        error('denoise_eeg:MissingDataset', ...
            'No .edf files found in %s\nSee data/README.md for dataset download instructions.', paths.eegDir);
    end
    [~, sortIdx] = sort({files.name});
    files = files(sortIdx);

    fs = 160;
    plotSeconds = 5;

    Record = {};
    Wavelet = {};
    SNR = [];
    MSE = [];
    RMSE = [];
    PRD = [];

    for i = 1:numel(files)
        edfPath = fullfile(paths.eegDir, files(i).name);
        [~, recordName, ~] = fileparts(edfPath);

        tt = edfread(edfPath);
        eegSignal = extract_eeg_channel(tt);
        nSamplesPlot = min(plotSeconds * fs, numel(eegSignal));
        t = (0:nSamplesPlot - 1) / fs;

        for j = 1:numel(wavelets)
            wName = wavelets{j};
            eegDenoised = wdenoise(eegSignal, level, 'Wavelet', wName);

            [snrVal, mseVal, rmseVal, prdVal] = compute_denoising_metrics(eegSignal, eegDenoised);

            Record{end + 1, 1} = recordName; %#ok<AGROW>
            Wavelet{end + 1, 1} = wName; %#ok<AGROW>
            SNR(end + 1, 1) = snrVal; %#ok<AGROW>
            MSE(end + 1, 1) = mseVal; %#ok<AGROW>
            RMSE(end + 1, 1) = rmseVal; %#ok<AGROW>
            PRD(end + 1, 1) = prdVal; %#ok<AGROW>

            if showPlots
                figTitle = sprintf('EEG %s (C3) - %s', recordName, wName);
                origTitle = sprintf('Raw EEG - %s (C3)', recordName);
                denTitle = sprintf('Wavelet Denoised EEG (%s, Level %d) - %s (C3)', ...
                    wName, level, recordName);
                plot_signal_comparison(t, eegSignal(1:nSamplesPlot), eegDenoised(1:nSamplesPlot), ...
                    figTitle, origTitle, denTitle);
            end
        end
    end

    results = table(Record, Wavelet, SNR, MSE, RMSE, PRD);
end

function eegSignal = extract_eeg_channel(tt)
% EXTRACT_EEG_CHANNEL Extract continuous C3 electrode vector from EDF timetable.
    vars = tt.Properties.VariableNames;
    if ismember('C3__', vars)
        rawCol = tt.C3__;
    elseif ismember('C3', vars)
        rawCol = tt.C3;
    else
        error('denoise_eeg:ChannelNotFound', 'C3 channel not found in EDF timetable.');
    end

    if iscell(rawCol)
        rawCol = cell2mat(rawCol);
    end
    eegSignal = double(rawCol(:));
end
