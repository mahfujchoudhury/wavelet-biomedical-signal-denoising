function results = denoise_emg(wavelets, level, showPlots)
% DENOISE_EMG Wavelet denoising and quantitative evaluation for EMG signals.
%   results = DENOISE_EMG() runs the 4-wavelet benchmark ({'db4','sym6',
%   'coif5','bior4.4'}) at decomposition level 6 on PhysioNet GRABMyo .dat
%   records in data/emg/ (32-channel int16, channel 1 = F1, Fs = 2048 Hz)
%   with comparison plots enabled.
%
%   results = DENOISE_EMG(wavelets, level, showPlots) customizes:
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

    files = dir(fullfile(paths.emgDir, '*.dat'));
    if isempty(files)
        error('denoise_emg:MissingDataset', ...
            'No .dat files found in %s\nSee data/README.md for dataset download instructions.', paths.emgDir);
    end
    [~, sortIdx] = sort({files.name});
    files = files(sortIdx);

    fs = 2048;
    numChannels = 32;
    targetChannel = 1; % F1 channel
    plotSeconds = 0.15;

    Record = {};
    Wavelet = {};
    SNR = [];
    MSE = [];
    RMSE = [];
    PRD = [];

    for i = 1:numel(files)
        datPath = fullfile(paths.emgDir, files(i).name);
        [~, recordName, ~] = fileparts(datPath);

        emgSignal = read_emg_channel(datPath, numChannels, targetChannel);
        nSamplesPlot = min(round(plotSeconds * fs), numel(emgSignal));
        t = (0:nSamplesPlot - 1) / fs;

        for j = 1:numel(wavelets)
            wName = wavelets{j};
            emgDenoised = wdenoise(emgSignal, level, 'Wavelet', wName);

            [snrVal, mseVal, rmseVal, prdVal] = compute_denoising_metrics(emgSignal, emgDenoised);

            Record{end + 1, 1} = recordName; %#ok<AGROW>
            Wavelet{end + 1, 1} = wName; %#ok<AGROW>
            SNR(end + 1, 1) = snrVal; %#ok<AGROW>
            MSE(end + 1, 1) = mseVal; %#ok<AGROW>
            RMSE(end + 1, 1) = rmseVal; %#ok<AGROW>
            PRD(end + 1, 1) = prdVal; %#ok<AGROW>

            if showPlots
                figTitle = sprintf('EMG %s (F1) - %s', recordName, wName);
                origTitle = sprintf('Original EMG - %s (F1)', recordName);
                denTitle = sprintf('Wavelet Denoised EMG (%s, Level %d) - %s (F1)', ...
                    wName, level, recordName);
                plot_signal_comparison(t, emgSignal(1:nSamplesPlot), emgDenoised(1:nSamplesPlot), ...
                    figTitle, origTitle, denTitle);
            end
        end
    end

    results = table(Record, Wavelet, SNR, MSE, RMSE, PRD);
end

function emgSignal = read_emg_channel(datPath, numChannels, channelIdx)
% READ_EMG_CHANNEL Read a single channel from an interleaved int16 .dat file.
    fid = fopen(datPath, 'r');
    if fid == -1
        error('denoise_emg:FileOpenFailed', 'Failed to open EMG file: %s', datPath);
    end
    cleanupObj = onCleanup(@() fclose(fid)); %#ok<NASGU>

    raw = fread(fid, [numChannels, Inf], 'int16');
    raw = raw';
    emgSignal = double(raw(:, channelIdx));
end
