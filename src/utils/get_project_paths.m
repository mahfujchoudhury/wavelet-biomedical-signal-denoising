function paths = get_project_paths()
% GET_PROJECT_PATHS Resolve repository directories relative to this utility.
%   paths = GET_PROJECT_PATHS() returns a struct with fields:
%     rootDir    - Repository root directory
%     dataDir    - Base directory for raw ECG/EEG/EMG datasets
%     ecgDir     - Path to data/ecg
%     eegDir     - Path to data/eeg
%     emgDir     - Path to data/emg
%     resultsDir - Path to results/

    utilsDir = fileparts(mfilename('fullpath'));
    srcDir = fileparts(utilsDir);
    rootDir = fileparts(srcDir);

    paths.rootDir = rootDir;
    paths.srcDir = srcDir;
    paths.dataDir = fullfile(rootDir, 'data');
    paths.ecgDir = fullfile(paths.dataDir, 'ecg');
    paths.eegDir = fullfile(paths.dataDir, 'eeg');
    paths.emgDir = fullfile(paths.dataDir, 'emg');
    paths.resultsDir = fullfile(rootDir, 'results');
end
